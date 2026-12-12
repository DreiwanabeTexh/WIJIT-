package com.wijit.wijit.overlay

import android.content.Context
import android.graphics.PixelFormat
import android.os.Handler
import android.os.Looper
import android.view.Gravity
import android.view.WindowManager
import io.flutter.FlutterInjector
import io.flutter.embedding.android.FlutterTextureView
import io.flutter.embedding.android.FlutterView
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.dart.DartExecutor
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.CopyOnWriteArrayList

/**
 * Owns the real bubble (ADR-0001 hybrid): a non-focusable, translucent WindowManager window hosting a
 * FlutterView on a second FlutterEngine that is created on show and destroyed when the bubble leaves.
 * Timing rules live in [OverlayLifecycle]. It decides nothing: it shows, hides and reports.
 * Must be used from the main thread.
 */
class OverlayController private constructor(private val context: Context) {
    private val listeners = CopyOnWriteArrayList<(EndReason) -> Unit>()

    private val mainHandler = Handler(Looper.getMainLooper())
    private var request: Map<String, Any?> = emptyMap()
    private var engine: FlutterEngine? = null
    private var view: FlutterView? = null

    private val scheduler = object : Scheduler {
        override fun postDelayed(delayMs: Long, task: () -> Unit): Cancelable {
            val r = Runnable { task() }
            mainHandler.postDelayed(r, delayMs)
            return object : Cancelable {
                override fun cancel() = mainHandler.removeCallbacks(r)
            }
        }
    }

    private val surface = object : OverlaySurface {
        override fun attach() = attachWindow()
        override fun detach() = detachWindow()
    }

    private val lifecycle = OverlayLifecycle(
        scheduler,
        surface,
        onEnded = { reason -> listeners.forEach { it(reason) } },
    )

    /** Called once per bubble that ends by tap or by timeout (not when hidden on request). */
    fun addListener(listener: (EndReason) -> Unit) = listeners.add(listener)

    fun removeListener(listener: (EndReason) -> Unit) = listeners.remove(listener)

    /** [request] is the map from the context-gate channel: pose, text, actionLabel, corner. */
    fun show(request: Map<String, Any?>) {
        this.request = request
        try {
            lifecycle.show(OverlayLifecycle.retractMsFrom(request))
        } catch (e: Exception) {
            lifecycle.hide() // never leave a half-built window or engine behind
            throw e
        }
    }

    fun hide() = lifecycle.hide()

    private fun attachWindow() {
        val loader = FlutterInjector.instance().flutterLoader()
        loader.startInitialization(context)
        loader.ensureInitializationComplete(context, null)

        val engine = FlutterEngine(context)
        MethodChannel(engine.dartExecutor.binaryMessenger, OVERLAY_CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "getRequest" -> result.success(request)
                // Spec 015: the sneaky peek hops between spots; Dart says where, native only moves.
                "moveTo" -> {
                    val args = call.arguments as? Map<*, *>
                    mainHandler.post { moveWindow(args?.get("stage") as? String, args?.get("corner") as? String) }
                    result.success(null)
                }
                "action" -> {
                    result.success(null)
                    // Not inside the engine's own callback: ending destroys this engine.
                    mainHandler.post { lifecycle.actionTapped() }
                }
                else -> result.notImplemented()
            }
        }
        engine.dartExecutor.executeDartEntrypoint(
            DartExecutor.DartEntrypoint(
                loader.findAppBundlePath(),
                "package:wijit/overlay/overlay_entrypoint.dart",
                "overlayMain",
            )
        )
        engine.lifecycleChannel.appIsResumed()

        val flutterView = FlutterView(context, FlutterTextureView(context))
        flutterView.attachToFlutterEngine(engine)

        val params = layoutParams(request["stage"] as? String, request["corner"] as? String)

        this.engine = engine
        this.view = flutterView
        windowManager().addView(flutterView, params)
    }

    /** The window for a [stage] (spec 015); see [OverlayGeometry.layoutFor]. */
    private fun layoutParams(stage: String?, corner: String?): WindowManager.LayoutParams {
        val d = context.resources.displayMetrics
        val l = OverlayGeometry.layoutFor(stage, corner, d.density, d.widthPixels)
        // Never focusable (constitution V); touches outside the window go to the app underneath. A walk-by
        // spans the screen, so it takes no touches at all.
        var flags = WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or WindowManager.LayoutParams.FLAG_NOT_TOUCH_MODAL
        if (!l.touchable) flags = flags or WindowManager.LayoutParams.FLAG_NOT_TOUCHABLE
        return WindowManager.LayoutParams(
            l.widthPx,
            l.heightPx,
            WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY,
            flags,
            PixelFormat.TRANSLUCENT,
        ).apply {
            // Flush to the screen edge so OJO is cropped by the real screen edges. We do not ask to draw
            // over the system bars (no LAYOUT_IN_SCREEN / NO_LIMITS), so with the 3-button bar OJO peeks
            // from just above it instead of hiding behind it.
            val v = when (l.v) {
                OverlayGeometry.V.TOP -> Gravity.TOP
                OverlayGeometry.V.CENTER -> Gravity.CENTER_VERTICAL
                OverlayGeometry.V.BOTTOM -> Gravity.BOTTOM
            }
            val h = when (l.h) {
                OverlayGeometry.H.START -> Gravity.START
                OverlayGeometry.H.CENTER -> Gravity.CENTER_HORIZONTAL
                OverlayGeometry.H.END -> Gravity.END
            }
            gravity = v or h
            x = 0
            y = l.yPx
        }
    }

    private fun moveWindow(stage: String?, corner: String?) {
        val v = view ?: return
        runCatching { windowManager().updateViewLayout(v, layoutParams(stage, corner)) }
    }

    private fun detachWindow() {
        view?.let {
            it.detachFromFlutterEngine()
            runCatching { windowManager().removeView(it) }
        }
        view = null
        engine?.destroy() // engine only lives while a bubble is showing (FR-010)
        engine = null
    }

    private fun windowManager() = context.getSystemService(Context.WINDOW_SERVICE) as WindowManager

    companion object {
        /** Private channel that exists only in the overlay engine. */
        const val OVERLAY_CHANNEL = "com.wijit/overlay"

        @Volatile
        private var instance: OverlayController? = null

        /**
         * One bubble owner for the whole process, so the app screen and the background service
         * share a single bubble (spec 011 FR-006).
         */
        fun get(context: Context): OverlayController =
            instance ?: synchronized(this) {
                instance ?: OverlayController(context.applicationContext).also { instance = it }
            }
    }
}
