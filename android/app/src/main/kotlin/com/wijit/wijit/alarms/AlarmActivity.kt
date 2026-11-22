package com.wijit.wijit.alarms

import android.app.Activity
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.graphics.Color
import android.os.Build
import android.os.Bundle
import android.view.Gravity
import android.view.WindowManager
import android.widget.Button
import android.widget.LinearLayout
import android.widget.TextView

/** The full-screen alarm shown over the lock screen: title, message, Stop and Snooze. Plain views, no layout file. */
class AlarmActivity : Activity() {
    private val ended = object : BroadcastReceiver() {
        override fun onReceive(context: Context, intent: Intent) = finish()
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O_MR1) {
            setShowWhenLocked(true)
            setTurnScreenOn(true)
        } else {
            @Suppress("DEPRECATION")
            window.addFlags(
                WindowManager.LayoutParams.FLAG_SHOW_WHEN_LOCKED or WindowManager.LayoutParams.FLAG_TURN_SCREEN_ON,
            )
        }
        window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)

        val title = intent.getStringExtra(AlarmRingService.EXTRA_TITLE).orEmpty().ifEmpty { "Alarm" }
        val message = intent.getStringExtra(AlarmRingService.EXTRA_MESSAGE).orEmpty()
        val pad = (24 * resources.displayMetrics.density).toInt()

        fun text(value: String, size: Float, bold: Boolean) = TextView(this).apply {
            text = value
            textSize = size
            gravity = Gravity.CENTER
            setTextColor(Color.WHITE)
            if (bold) setTypeface(typeface, android.graphics.Typeface.BOLD)
            setPadding(0, pad / 2, 0, pad / 2)
        }

        fun button(label: String, action: String) = Button(this).apply {
            text = label
            setOnClickListener {
                startService(Intent(this@AlarmActivity, AlarmRingService::class.java).setAction(action))
            }
        }

        setContentView(
            LinearLayout(this).apply {
                orientation = LinearLayout.VERTICAL
                gravity = Gravity.CENTER
                setBackgroundColor(Color.parseColor("#3B2A63"))
                setPadding(pad, pad, pad, pad)
                addView(text("OJO", 20f, true))
                addView(text(title, 34f, true))
                if (message.isNotEmpty()) addView(text(message, 18f, false))
                addView(button("Stop", AlarmRingService.ACTION_STOP))
                addView(button("Snooze 5 min", AlarmRingService.ACTION_SNOOZE))
            },
        )
    }

    override fun onStart() {
        super.onStart()
        val filter = IntentFilter(AlarmRingService.ACTION_ENDED)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            registerReceiver(ended, filter, Context.RECEIVER_NOT_EXPORTED)
        } else {
            @Suppress("UnspecifiedRegisterReceiverFlag")
            registerReceiver(ended, filter)
        }
    }

    override fun onStop() {
        runCatching { unregisterReceiver(ended) }
        super.onStop()
    }
}
