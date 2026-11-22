package com.wijit.wijit

import com.wijit.wijit.alarms.AlarmChannelHandler
import com.wijit.wijit.contextgate.ContextGateHandler
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    private var gate: ContextGateHandler? = null
    private var alarms: AlarmChannelHandler? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        // Built from the application context so they work with no visible Activity (spec 004 FR-012).
        gate = ContextGateHandler(applicationContext).also { it.register(messenger) }
        alarms = AlarmChannelHandler(applicationContext).also { it.register(messenger) }
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        gate?.unregister() // the background service's handlers keep working
        gate = null
        alarms?.unregister()
        alarms = null
        super.cleanUpFlutterEngine(flutterEngine)
    }
}
