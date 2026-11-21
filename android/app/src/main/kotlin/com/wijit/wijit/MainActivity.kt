package com.wijit.wijit

import android.content.Context
import android.content.Intent
import android.graphics.Color
import android.graphics.PixelFormat
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.view.Gravity
import android.view.WindowManager
import android.widget.TextView
import android.os.SystemClock
import io.flutter.FlutterInjector
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.android.FlutterTextureView
import io.flutter.embedding.android.FlutterView
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.dart.DartExecutor
import io.flutter.embedding.engine.renderer.FlutterUiDisplayListener

// SPIKE ONLY (ADR-0001). Not production code.
class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        handle(intent)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        handle(intent)
    }

    private fun handle(i: Intent?) {
        if (i?.getBooleanExtra("spike_flutter_overlay", false) == true) {
            SpikeFlutterOverlay.show(applicationContext)
            moveTaskToBack(true)
        }
        if (i?.getBooleanExtra("spike_overlay", false) == true) {
            SpikeOverlay.show(applicationContext)
            moveTaskToBack(true)
        }
    }
}

object SpikeOverlay {
    private var view: TextView? = null

    fun show(ctx: Context) {
        val t0 = System.nanoTime()
        val wm = ctx.getSystemService(Context.WINDOW_SERVICE) as WindowManager
        view?.let { runCatching { wm.removeView(it) } }
        val v = TextView(ctx).apply {
            text = "OJO: Had some water lately?   [In a bit]"
            setTextColor(Color.WHITE)
            setBackgroundColor(Color.argb(200, 30, 30, 30))
            setPadding(32, 24, 32, 24)
        }
        val lp = WindowManager.LayoutParams(
            WindowManager.LayoutParams.WRAP_CONTENT,
            WindowManager.LayoutParams.WRAP_CONTENT,
            WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY,
            WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE,
            PixelFormat.TRANSLUCENT
        ).apply { gravity = Gravity.BOTTOM or Gravity.START; x = 24; y = 160 }
        wm.addView(v, lp)
        view = v
        android.util.Log.i("SPIKE", "native overlay addView took ${(System.nanoTime() - t0) / 1_000_000} ms")
        Handler(Looper.getMainLooper()).postDelayed({
            runCatching { wm.removeView(v) }
            android.util.Log.i("SPIKE", "native overlay retracted")
        }, 10_000)
    }
}

object SpikeFlutterOverlay {
    fun show(ctx: Context) {
        val t0 = SystemClock.elapsedRealtime()
        val loader = FlutterInjector.instance().flutterLoader()
        loader.startInitialization(ctx)
        loader.ensureInitializationComplete(ctx, null)
        val engine = FlutterEngine(ctx)
        engine.dartExecutor.executeDartEntrypoint(
            DartExecutor.DartEntrypoint(loader.findAppBundlePath(), "overlayMain")
        )
        engine.lifecycleChannel.appIsResumed()
        val fv = FlutterView(ctx, FlutterTextureView(ctx))
        val d = ctx.resources.displayMetrics.density
        val lp = WindowManager.LayoutParams(
            (340 * d).toInt(), (96 * d).toInt(),
            WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY,
            WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE,
            PixelFormat.TRANSLUCENT
        ).apply { gravity = Gravity.BOTTOM or Gravity.START; x = 24; y = 160 }
        fv.addOnFirstFrameRenderedListener(object : FlutterUiDisplayListener {
            override fun onFlutterUiDisplayed() {
                android.util.Log.i("SPIKE", "flutter overlay first frame after ${SystemClock.elapsedRealtime() - t0} ms")
            }
            override fun onFlutterUiNoLongerDisplayed() {}
        })
        val wm = ctx.getSystemService(Context.WINDOW_SERVICE) as WindowManager
        fv.attachToFlutterEngine(engine)
        wm.addView(fv, lp)
        android.util.Log.i("SPIKE", "flutter overlay addView done after ${SystemClock.elapsedRealtime() - t0} ms")
        Handler(Looper.getMainLooper()).postDelayed({
            fv.detachFromFlutterEngine()
            runCatching { wm.removeView(fv) }
            engine.destroy()
            android.util.Log.i("SPIKE", "flutter overlay retracted + engine destroyed")
        }, 10_000)
    }
}
