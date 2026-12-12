package com.wijit.wijit.background

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.util.Log

/**
 * Video demos, experimental build only (enabled by the `demoTrigger` manifest placeholder): passes
 * the string extras of an adb broadcast to OJO's background engine, where Dart builds and shows a
 * real bubble (lib/background/demo_trigger.dart). Decides nothing itself. Needs background mode on.
 *
 *   adb shell am broadcast -n com.wijit.wijit.exp/com.wijit.wijit.background.DemoTriggerReceiver --es what water
 */
class DemoTriggerReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val service = OjoService.instance
        if (service == null) {
            Log.w(TAG, "DEMO_NO_SERVICE turn on Keep OJO running first")
            return
        }
        val extras = intent.extras ?: return
        val args = extras.keySet().mapNotNull { key -> extras.getString(key)?.let { key to it } }.toMap()
        service.demo(args)
    }

    private companion object {
        const val TAG = "WijitDemo"
    }
}
