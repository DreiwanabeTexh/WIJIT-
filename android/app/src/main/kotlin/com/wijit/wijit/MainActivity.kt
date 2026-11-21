package com.wijit.wijit

import com.wijit.wijit.contextgate.ContextGateHandler
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Built from the application context so the gate works with no visible Activity (spec 004 FR-012).
        ContextGateHandler(applicationContext).register(flutterEngine.dartExecutor.binaryMessenger)
    }
}
