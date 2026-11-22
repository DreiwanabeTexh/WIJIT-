package com.wijit.wijit.alarms

import android.content.Context
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * Channel `com.wijit/alarms` (spec 012). Kotlin rings and reports; Dart decides which alarms exist.
 * Registered on every engine that needs it (the app screen and the background service); several can coexist.
 */
class AlarmChannelHandler(context: Context) : MethodChannel.MethodCallHandler {
    private val scheduling = AlarmScheduling(context)
    private var channel: MethodChannel? = null

    private val listener: (Int, String) -> Unit = { id, type ->
        channel?.invokeMethod("alarmEvent", mapOf("id" to id, "type" to type))
    }

    fun register(messenger: BinaryMessenger) {
        unregister()
        channel = MethodChannel(messenger, CHANNEL).also { it.setMethodCallHandler(this) }
        AlarmEvents.add(listener)
    }

    fun unregister() {
        AlarmEvents.remove(listener)
        channel?.setMethodCallHandler(null)
        channel = null
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "schedule" -> schedule(call, result)
            "cancel" -> {
                val id = (call.argument<Number>("id"))?.toInt()
                if (id == null) {
                    result.error("bad_request", "id is required", null)
                } else {
                    scheduling.cancel(id)
                    result.success(null)
                }
            }
            "pending" -> result.success(
                scheduling.store.all().map {
                    mapOf(
                        "id" to it.id,
                        "atMillis" to it.atMillis,
                        "title" to it.title,
                        "message" to it.message,
                        "kind" to it.kind,
                    )
                }
            )
            else -> result.notImplemented()
        }
    }

    private fun schedule(call: MethodCall, result: MethodChannel.Result) {
        val id = call.argument<Number>("id")?.toInt()
        val at = call.argument<Number>("atMillis")?.toLong()
        if (id == null || at == null) {
            result.error("bad_request", "id and atMillis are required", null)
            return
        }
        if (at <= System.currentTimeMillis()) {
            result.error("time_in_past", "The alarm time has already passed.", null)
            return
        }
        try {
            scheduling.schedule(
                StoredAlarm(
                    id = id,
                    atMillis = at,
                    title = call.argument<String>("title").orEmpty(),
                    message = call.argument<String>("message").orEmpty(),
                    kind = call.argument<String>("kind") ?: "alarm",
                ),
            )
            result.success(null)
        } catch (e: SecurityException) {
            // Exact-alarm permission missing or revoked (Android 12/12L only; Android 13+ grants it at install).
            android.util.Log.e("WIJIT_ALARM", "exact alarm not allowed", e)
            result.error("exact_alarm_not_allowed", e.message, null)
        } catch (e: Exception) {
            android.util.Log.e("WIJIT_ALARM", "schedule failed", e)
            result.error("schedule_failed", e.message, null)
        }
    }

    companion object {
        const val CHANNEL = "com.wijit/alarms"
    }
}
