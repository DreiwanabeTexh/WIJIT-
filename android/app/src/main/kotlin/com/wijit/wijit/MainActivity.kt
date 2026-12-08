package com.wijit.wijit

import com.wijit.wijit.alarms.AlarmChannelHandler
import com.wijit.wijit.apps.InstalledAppsHandler
import com.wijit.wijit.background.BackgroundPrefs
import com.wijit.wijit.background.OjoService
import com.wijit.wijit.contextgate.ContextGateHandler
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    private var gate: ContextGateHandler? = null
    private var alarms: AlarmChannelHandler? = null
    private var apps: InstalledAppsHandler? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        // Built from the application context so they work with no visible Activity (spec 004 FR-012).
        gate = ContextGateHandler(applicationContext).also { it.register(messenger) }
        alarms = AlarmChannelHandler(applicationContext).also { it.register(messenger) }
        apps = InstalledAppsHandler(applicationContext).also { it.register(messenger) }
    }

    override fun onResume() {
        super.onResume()
        // Some phones (TECNO, Xiaomi...) block the boot restart. If the user left background mode on
        // and it is not running, opening the app brings it back. Only the user's own choice.
        if (BackgroundPrefs.isOn(this) && !OjoService.running) {
            runCatching { OjoService.start(applicationContext) }
        }
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        gate?.unregister() // the background service's handlers keep working
        gate = null
        alarms?.unregister()
        alarms = null
        apps?.unregister()
        apps = null
        super.cleanUpFlutterEngine(flutterEngine)
    }
}
