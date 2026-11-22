package com.wijit.wijit.alarms

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.graphics.drawable.Icon
import android.media.AudioAttributes
import android.media.MediaPlayer
import android.media.RingtoneManager
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.os.VibrationEffect
import android.os.Vibrator

/**
 * Rings one alarm: looping alarm-category sound (so Do Not Disturb's alarm exception lets it through),
 * vibration, and a full-screen notification to [AlarmActivity] with Stop and Snooze. It stops itself
 * after [AlarmTiming.AUTO_STOP_MS]. A foreground service, so it works with the app closed and the phone locked.
 */
class AlarmRingService : Service() {
    private val handler = Handler(Looper.getMainLooper())
    private var player: MediaPlayer? = null
    private var current: StoredAlarm? = null
    private val autoStop = Runnable { finish("stopped") }

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        when (intent?.action) {
            ACTION_STOP -> finish("stopped")
            ACTION_SNOOZE -> snooze()
            else -> {
                val alarm = fromIntent(intent)
                if (alarm == null) {
                    stopSelf()
                } else {
                    start(alarm)
                }
            }
        }
        return START_NOT_STICKY
    }

    private fun start(alarm: StoredAlarm) {
        current = alarm
        showNotification(alarm)
        AlarmEvents.emit(alarm.id, "rang")
        if (player == null) {
            startSound()
            startVibration()
        }
        handler.removeCallbacks(autoStop)
        handler.postDelayed(autoStop, AlarmTiming.AUTO_STOP_MS)
    }

    private fun snooze() {
        val alarm = current
        if (alarm != null) {
            AlarmScheduling(this).schedule(alarm.copy(atMillis = System.currentTimeMillis() + AlarmTiming.SNOOZE_MS))
            AlarmEvents.emit(alarm.id, "snoozed")
        }
        end()
    }

    private fun finish(event: String) {
        current?.let { AlarmEvents.emit(it.id, event) }
        end()
    }

    private fun end() {
        handler.removeCallbacks(autoStop)
        player?.let {
            runCatching { it.stop() }
            it.release()
        }
        player = null
        vibrator()?.cancel()
        sendBroadcast(Intent(ACTION_ENDED).setPackage(packageName))
        current = null
        stopForeground(STOP_FOREGROUND_REMOVE)
        stopSelf()
    }

    private fun startSound() {
        val uri = RingtoneManager.getDefaultUri(RingtoneManager.TYPE_ALARM)
            ?: RingtoneManager.getDefaultUri(RingtoneManager.TYPE_NOTIFICATION)
        runCatching {
            player = MediaPlayer().apply {
                setAudioAttributes(
                    AudioAttributes.Builder()
                        .setUsage(AudioAttributes.USAGE_ALARM)
                        .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                        .build()
                )
                setDataSource(this@AlarmRingService, uri)
                isLooping = true
                prepare()
                start()
            }
        }
    }

    @Suppress("DEPRECATION")
    private fun vibrator(): Vibrator? = getSystemService(Context.VIBRATOR_SERVICE) as? Vibrator

    @Suppress("DEPRECATION")
    private fun startVibration() {
        val v = vibrator() ?: return
        val pattern = longArrayOf(0, 700, 500)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            v.vibrate(VibrationEffect.createWaveform(pattern, 0))
        } else {
            v.vibrate(pattern, 0)
        }
    }

    private fun showNotification(alarm: StoredAlarm) {
        val manager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        val builder: Notification.Builder
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            manager.createNotificationChannel(
                NotificationChannel(CHANNEL_ID, "OJO alarms", NotificationManager.IMPORTANCE_HIGH).apply {
                    setSound(null, null) // the service plays the looping sound itself
                    enableVibration(false)
                }
            )
            builder = Notification.Builder(this, CHANNEL_ID)
        } else {
            @Suppress("DEPRECATION")
            builder = Notification.Builder(this).setPriority(Notification.PRIORITY_MAX)
        }

        val screen = PendingIntent.getActivity(
            this, 0,
            Intent(this, AlarmActivity::class.java)
                .putExtra(EXTRA_ID, alarm.id).putExtra(EXTRA_TITLE, alarm.title).putExtra(EXTRA_MESSAGE, alarm.message)
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
        fun action(label: String, action: String, request: Int) = Notification.Action.Builder(
            Icon.createWithResource(this, android.R.drawable.ic_menu_close_clear_cancel),
            label,
            PendingIntent.getService(
                this, request, Intent(this, AlarmRingService::class.java).setAction(action),
                PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
            ),
        ).build()

        val notification = builder
            .setContentTitle(alarm.title.ifEmpty { "Alarm" })
            .setContentText(alarm.message.ifEmpty { "OJO alarm" })
            .setSmallIcon(applicationInfo.icon)
            .setCategory(Notification.CATEGORY_ALARM)
            .setOngoing(true)
            .setContentIntent(screen)
            .setFullScreenIntent(screen, true)
            .addAction(action("Stop", ACTION_STOP, 1))
            .addAction(action("Snooze 5 min", ACTION_SNOOZE, 2))
            .build()

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            startForeground(NOTIFICATION_ID, notification, ServiceInfo.FOREGROUND_SERVICE_TYPE_MEDIA_PLAYBACK)
        } else {
            startForeground(NOTIFICATION_ID, notification)
        }
    }

    override fun onDestroy() {
        handler.removeCallbacks(autoStop)
        player?.release()
        player = null
        vibrator()?.cancel()
        super.onDestroy()
    }

    companion object {
        const val ACTION_STOP = "com.wijit.wijit.ALARM_STOP"
        const val ACTION_SNOOZE = "com.wijit.wijit.ALARM_SNOOZE"

        /** Sent (inside the app) when the alarm ends, so the alarm screen can close. */
        const val ACTION_ENDED = "com.wijit.wijit.ALARM_ENDED"

        const val EXTRA_ID = "id"
        const val EXTRA_TITLE = "title"
        const val EXTRA_MESSAGE = "message"
        private const val EXTRA_AT = "at"
        private const val EXTRA_KIND = "kind"
        private const val CHANNEL_ID = "ojo_alarm"
        private const val NOTIFICATION_ID = 2001

        fun ring(context: Context, alarm: StoredAlarm) {
            val intent = Intent(context, AlarmRingService::class.java)
                .putExtra(EXTRA_ID, alarm.id).putExtra(EXTRA_AT, alarm.atMillis)
                .putExtra(EXTRA_TITLE, alarm.title).putExtra(EXTRA_MESSAGE, alarm.message)
                .putExtra(EXTRA_KIND, alarm.kind)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                context.startForegroundService(intent)
            } else {
                context.startService(intent)
            }
        }

        private fun fromIntent(intent: Intent?): StoredAlarm? {
            if (intent == null || !intent.hasExtra(EXTRA_ID)) return null
            return StoredAlarm(
                id = intent.getIntExtra(EXTRA_ID, 0),
                atMillis = intent.getLongExtra(EXTRA_AT, System.currentTimeMillis()),
                title = intent.getStringExtra(EXTRA_TITLE).orEmpty(),
                message = intent.getStringExtra(EXTRA_MESSAGE).orEmpty(),
                kind = intent.getStringExtra(EXTRA_KIND) ?: "alarm",
            )
        }
    }
}
