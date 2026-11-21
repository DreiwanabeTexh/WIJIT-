package com.wijit.wijit

import com.wijit.wijit.contextgate.ContextGateHandler
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    private var gate: ContextGateHandler? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Built from the application context so the gate works with no visible Activity (spec 004 FR-012).
        gate = ContextGateHandler(applicationContext).also {
            it.register(flutterEngine.dartExecutor.binaryMessenger)
        }
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        gate?.unregister() // the background service's handler keeps working
        gate = null
        super.cleanUpFlutterEngine(flutterEngine)
    }
}
