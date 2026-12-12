package com.wijit.wijit.background

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.IBinder
import com.wijit.wijit.MainActivity
import com.wijit.wijit.alarms.AlarmChannelHandler
import com.wijit.wijit.contextgate.ContextGateHandler
import io.flutter.FlutterInjector
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.dart.DartExecutor
import io.flutter.plugin.common.MethodChannel

/**
 * Foreground service for background mode (spec 011). While it runs, a headless FlutterEngine runs
 * `backgroundMain` (lib/background/background_entrypoint.dart) so OJO's Dart logic stays alive after
 * the app screen is closed, and can show the bubble through the same overlay engine as the screen.
 *
 * It hosts the engine and the required notification only; it decides nothing. Opt-in: only the
 * user's switch starts it. One engine, however many times it is started.
 */
class OjoService : Service() {
    private var engine: FlutterEngine? = null
    private var gate: ContextGateHandler? = null
    private var alarms: AlarmChannelHandler? = null
    private var backgroundChannel: MethodChannel? = null
    private var dartReady = false
    private var pendingNudgeSeconds: Int? = null
    private var pendingDemo: Map<String, String>? = null

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        showNotification()
        running = true
        instance = this
        ensureEngine()
        if (intent != null && intent.hasExtra(EXTRA_NUDGE_IN_SECONDS)) {
            val seconds = intent.getIntExtra(EXTRA_NUDGE_IN_SECONDS, 0)
            if (seconds > 0) nudgeIn(seconds)
        }
        return START_STICKY
    }

    private fun ensureEngine() {
        if (engine != null) return // starting twice must not create a second engine (FR-004)

        val loader = FlutterInjector.instance().flutterLoader()
        loader.startInitialization(applicationContext)
        loader.ensureInitializationComplete(applicationContext, null)

        val engine = FlutterEngine(applicationContext)
        val messenger = engine.dartExecutor.binaryMessenger

        // Same bridge as the app screen: Dart here can call showOverlay and gets bubble events.
        gate = ContextGateHandler(applicationContext).also { it.register(messenger) }
        alarms = AlarmChannelHandler(applicationContext).also { it.register(messenger) }

        backgroundChannel = MethodChannel(messenger, BACKGROUND_CHANNEL).also { channel ->
            channel.setMethodCallHandler { call, result ->
                if (call.method == "ready") {
                    dartReady = true
                    pendingNudgeSeconds?.let { channel.invokeMethod("nudgeIn", it) }
                    pendingNudgeSeconds = null
                    pendingDemo?.let { channel.invokeMethod("demo", it) }
                    pendingDemo = null
                    result.success(null)
                } else {
                    result.notImplemented()
                }
            }
        }

        engine.dartExecutor.executeDartEntrypoint(
            DartExecutor.DartEntrypoint(
                loader.findAppBundlePath(),
                "package:wijit/background/background_entrypoint.dart",
                "backgroundMain",
            )
        )
        this.engine = engine
    }

    private fun nudgeIn(seconds: Int) {
        if (dartReady) backgroundChannel?.invokeMethod("nudgeIn", seconds) else pendingNudgeSeconds = seconds
    }

    /** Video demos (exp build): hands the adb arguments to Dart, which builds the bubble. */
    fun demo(args: Map<String, String>) {
        if (dartReady) backgroundChannel?.invokeMethod("demo", args) else pendingDemo = args
    }

    private fun showNotification() {
        val manager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        val builder: Notification.Builder
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            manager.createNotificationChannel(
                NotificationChannel(CHANNEL_ID, "OJO background mode", NotificationManager.IMPORTANCE_LOW)
            )
            builder = Notification.Builder(this, CHANNEL_ID)
        } else {
            @Suppress("DEPRECATION")
            builder = Notification.Builder(this)
        }
        val open = PendingIntent.getActivity(
            this, 0, Intent(this, MainActivity::class.java),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
        val notification = builder
            .setContentTitle("OJO is keeping watch")
            .setContentText("Tap to open WIJIT. Turn this off in the app.")
            .setSmallIcon(applicationInfo.icon)
            .setContentIntent(open)
            .setOngoing(true)
            .build()

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
            startForeground(NOTIFICATION_ID, notification, android.content.pm.ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE)
        } else {
            startForeground(NOTIFICATION_ID, notification)
        }
    }

    override fun onDestroy() {
        running = false
        if (instance === this) instance = null
        gate?.unregister() // only this engine's handler; the app screen's keeps working
        gate = null
        alarms?.unregister()
        alarms = null
        engine?.destroy()
        engine = null
        backgroundChannel = null
        super.onDestroy()
    }

    companion object {
        private const val BACKGROUND_CHANNEL = "com.wijit/background"
        private const val CHANNEL_ID = "ojo_background"
        private const val NOTIFICATION_ID = 1001
        private const val EXTRA_NUDGE_IN_SECONDS = "nudgeInSeconds"

        @Volatile
        var running = false
            private set

        /** The running service, for [DemoTriggerReceiver] (same process, main thread). */
        @Volatile
        var instance: OjoService? = null
            private set

        /** [demoNudgeInSeconds] is a development aid used only by tool/background_debug.dart. */
        fun start(context: Context, demoNudgeInSeconds: Int? = null) {
            BackgroundPrefs.set(context, true) // remembered so a reboot can bring it back (spec 012)
            val intent = Intent(context, OjoService::class.java)
            demoNudgeInSeconds?.let { intent.putExtra(EXTRA_NUDGE_IN_SECONDS, it) }
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                context.startForegroundService(intent)
            } else {
                context.startService(intent)
            }
            running = true // the app's switch reads this right away, before onStartCommand runs
        }

        fun stop(context: Context) {
            BackgroundPrefs.set(context, false) // the user turned it off: do not restart after a reboot
            context.stopService(Intent(context, OjoService::class.java))
        }
    }
}

/** Remembers only whether the user has background mode ON, so it can come back after a reboot. */
object BackgroundPrefs {
    private fun prefs(context: Context) =
        context.applicationContext.getSharedPreferences("wijit_background", Context.MODE_PRIVATE)

    fun isOn(context: Context): Boolean = prefs(context).getBoolean("on", false)

    fun set(context: Context, on: Boolean) {
        prefs(context).edit().putBoolean("on", on).commit()
    }
}
