package com.wijit.wijit.contextgate

import android.app.AppOpsManager
import android.app.NotificationManager
import android.app.usage.UsageEvents
import android.app.usage.UsageStatsManager
import android.content.Context
import android.content.Intent
import android.content.pm.ApplicationInfo
import android.content.pm.PackageManager
import android.hardware.display.DisplayManager
import android.media.AudioAttributes
import android.media.AudioFormat
import android.media.AudioManager
import android.media.AudioTrack
import android.net.Uri
import android.os.Build
import android.os.PowerManager
import android.os.Process
import android.provider.Settings
import android.view.Display
import android.view.Surface
import com.wijit.wijit.background.OjoService
import com.wijit.wijit.overlay.EndReason
import com.wijit.wijit.overlay.OverlayController
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * Thin bridge for channel `com.wijit/context_gate` (spec 004, contract in
 * specs/004-context-gate/contracts/context-gate-channel.md).
 *
 * It REPORTS FACTS ONLY. Deciding whether a nudge is suppressed happens in Dart. A fact that cannot
 * be determined is sent as null, never as false. It is built from the application context, so it
 * works with no visible Activity. Foreground-app data is read on demand and never stored or sent.
 */
class ContextGateHandler(private val context: Context) : MethodChannel.MethodCallHandler {

    private var channel: MethodChannel? = null

    /** One bubble owner for the whole process (shared with the background service). */
    private val overlay = OverlayController.get(context)

    /** One gravity reading per snapshot, for "is the user lying down?" (spec 016). */
    private val gravity = GravityProbe(context)

    // Native -> Dart. Exactly one of these per bubble that ends by itself or by tap.
    private val overlayListener: (EndReason) -> Unit = { reason ->
        val name = when (reason) {
            EndReason.ACTION_TAPPED -> "actionTapped"
            EndReason.RETRACTED -> "retracted"
        }
        channel?.invokeMethod("overlayEvent", name)
    }

    /** Attach to an engine (the app screen's, or the background service's). Several can coexist. */
    fun register(messenger: BinaryMessenger) {
        unregister()
        channel = MethodChannel(messenger, CHANNEL).also { it.setMethodCallHandler(this) }
        overlay.addListener(overlayListener)
    }

    /** Detach when that engine goes away. Does not touch a bubble that is showing. */
    fun unregister() {
        overlay.removeListener(overlayListener)
        channel?.setMethodCallHandler(null)
        channel = null
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "snapshot" -> gravity.read { g -> result.success(snapshot(g)) }
            "hasOverlayPermission" -> result.success(hasOverlayPermission())
            "hasUsageAccess" -> result.success(hasUsageAccess())
            "hasNotificationPermission" -> result.success(hasNotificationPermission())
            "requestNotificationPermission" -> {
                // Opens this app's notification settings; the app re-checks when the user returns.
                openSettings(
                    Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS)
                        .putExtra(Settings.EXTRA_APP_PACKAGE, context.packageName)
                )
                result.success(null)
            }
            "requestOverlayPermission" -> {
                openSettings(
                    Intent(Settings.ACTION_MANAGE_OVERLAY_PERMISSION, Uri.parse("package:${context.packageName}"))
                )
                result.success(null)
            }
            "requestUsageAccess" -> {
                openSettings(Intent(Settings.ACTION_USAGE_ACCESS_SETTINGS))
                result.success(null)
            }
            "showOverlay" -> showOverlay(call, result)
            "hideOverlay" -> {
                overlay.hide()
                result.success(null)
            }
            // Development harness only (tool/context_gate_probe.dart); refused in release builds.
            "debugSetAudioMode" -> debugOnly(result) {
                (context.getSystemService(Context.AUDIO_SERVICE) as AudioManager).mode =
                    call.argument<Int>("mode") ?: AudioManager.MODE_NORMAL
            }
            "debugPlaySilence" -> debugOnly(result) { debugSilence(call.argument<Boolean>("on") == true) }
            "startBackground" -> startBackground(call, result)
            "stopBackground" -> {
                OjoService.stop(context)
                result.success(null)
            }
            "isBackgroundRunning" -> result.success(OjoService.running)
            else -> result.notImplemented()
        }
    }

    /** Runs [block] only when this app is debuggable (never in a release build). */
    private fun debugOnly(result: MethodChannel.Result, block: () -> Unit) {
        val debuggable = (context.applicationInfo.flags and ApplicationInfo.FLAG_DEBUGGABLE) != 0
        if (!debuggable) {
            result.notImplemented()
            return
        }
        try {
            block()
            result.success(null)
        } catch (e: Exception) {
            result.error("debug_failed", e.message, null)
        }
    }

    private var silenceTrack: AudioTrack? = null

    /** Plays endless silent media so `AudioManager.isMusicActive` is true, without any sound. */
    private fun debugSilence(on: Boolean) {
        silenceTrack?.let {
            it.stop()
            it.release()
        }
        silenceTrack = null
        if (!on) return
        val rate = 8000
        val silence = ByteArray(rate * 2) // one second of 16-bit mono zeros
        val track = AudioTrack.Builder()
            .setAudioAttributes(
                AudioAttributes.Builder()
                    .setUsage(AudioAttributes.USAGE_MEDIA)
                    .setContentType(AudioAttributes.CONTENT_TYPE_MUSIC)
                    .build()
            )
            .setAudioFormat(
                AudioFormat.Builder()
                    .setEncoding(AudioFormat.ENCODING_PCM_16BIT)
                    .setSampleRate(rate)
                    .setChannelMask(AudioFormat.CHANNEL_OUT_MONO)
                    .build()
            )
            .setBufferSizeInBytes(silence.size)
            .setTransferMode(AudioTrack.MODE_STATIC)
            .build()
        track.write(silence, 0, silence.size)
        track.setLoopPoints(0, rate, -1)
        track.play()
        silenceTrack = track
    }

    private fun startBackground(call: MethodCall, result: MethodChannel.Result) {
        try {
            // `demoNudgeInSeconds` is a development aid; the app itself never sends it.
            OjoService.start(context, call.argument<Int>("demoNudgeInSeconds"))
            result.success(null)
        } catch (e: Exception) {
            result.error("service_failed", e.message, null)
        }
    }

    private fun showOverlay(call: MethodCall, result: MethodChannel.Result) {
        // Never ask for the permission here (constitution VI): refuse with a clear reason.
        if (!hasOverlayPermission()) {
            result.error("no_overlay_permission", "The overlay permission is not granted.", null)
            return
        }
        try {
            @Suppress("UNCHECKED_CAST")
            overlay.show((call.arguments as? Map<String, Any?>) ?: emptyMap())
            result.success(null)
        } catch (e: Exception) {
            result.error("overlay_failed", e.message, null)
        }
    }

    private fun snapshot(gravity: List<Double>?): Map<String, Any?> {
        val pkg = foregroundPackage()
        return mapOf(
            "foregroundPackage" to pkg,
            "isGameLikely" to GameDetector.isGameLikely(pkg, isCategoryGame(pkg)),
            "isFullscreenLandscapeVideo" to isFullscreenLandscapeVideo(),
            "isInCall" to isInCall(),
            "isDnd" to isDnd(),
            "screenOnSinceMs" to screenOnSince(),
            "screenOnTodayMs" to screenOnToday(),
            "gravity" to gravity,
            "displayRotation" to displayRotation(),
        )
    }

    /** Surface.ROTATION_0..270 as 0..3 (spec 016), or null. */
    private fun displayRotation(): Int? = runCatching {
        val dm = context.getSystemService(Context.DISPLAY_SERVICE) as DisplayManager
        dm.getDisplay(Display.DEFAULT_DISPLAY).rotation
    }.getOrNull()

    /** Start of the current unbroken phone use (D6). Needs usage access and Android 9+, else null. */
    private fun screenOnSince(): Long? = runCatching {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.P || !hasUsageAccess()) return null
        val pm = context.getSystemService(Context.POWER_SERVICE) as PowerManager
        val usm = context.getSystemService(Context.USAGE_STATS_SERVICE) as UsageStatsManager
        val end = System.currentTimeMillis()
        val events = usm.queryEvents(end - FOREGROUND_LOOKBACK_MS, end)
        val e = UsageEvents.Event()
        val list = ArrayList<Pair<Int, Long>>()
        while (events.hasNextEvent()) {
            events.getNextEvent(e)
            if (e.eventType in ScreenSession.SCREEN_INTERACTIVE..ScreenSession.KEYGUARD_HIDDEN) {
                list.add(e.eventType to e.timeStamp)
            }
        }
        ScreenSession.since(list, pm.isInteractive)
    }.getOrNull()

    /** Phone use since local midnight (spec 014), in ms. Needs usage access and Android 9+, else null. */
    private fun screenOnToday(): Long? = runCatching {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.P || !hasUsageAccess()) return null
        val pm = context.getSystemService(Context.POWER_SERVICE) as PowerManager
        val usm = context.getSystemService(Context.USAGE_STATS_SERVICE) as UsageStatsManager
        val now = System.currentTimeMillis()
        val startOfDay = java.util.Calendar.getInstance().apply {
            set(java.util.Calendar.HOUR_OF_DAY, 0)
            set(java.util.Calendar.MINUTE, 0)
            set(java.util.Calendar.SECOND, 0)
            set(java.util.Calendar.MILLISECOND, 0)
        }.timeInMillis
        val events = usm.queryEvents(startOfDay, now)
        val e = UsageEvents.Event()
        val list = ArrayList<Pair<Int, Long>>()
        while (events.hasNextEvent()) {
            events.getNextEvent(e)
            if (e.eventType in ScreenSession.SCREEN_INTERACTIVE..ScreenSession.KEYGUARD_HIDDEN) {
                list.add(e.eventType to e.timeStamp)
            }
        }
        ScreenSession.todayTotal(list, startOfDay, now, pm.isInteractive)
    }.getOrNull()

    /** Latest app with a "resumed" event and no later "paused" event. Needs usage access, else null. */
    private fun foregroundPackage(): String? = runCatching {
        if (!hasUsageAccess()) return null
        val usm = context.getSystemService(Context.USAGE_STATS_SERVICE) as UsageStatsManager
        val end = System.currentTimeMillis()
        // 24 h: events only exist on app switches, so a short window would lose a long game session.
        val events = usm.queryEvents(end - FOREGROUND_LOOKBACK_MS, end)
        val e = UsageEvents.Event()
        var current: String? = null
        while (events.hasNextEvent()) {
            events.getNextEvent(e)
            when (e.eventType) {
                UsageEvents.Event.ACTIVITY_RESUMED -> current = e.packageName
                UsageEvents.Event.ACTIVITY_PAUSED -> if (e.packageName == current) current = null
            }
        }
        current
    }.getOrNull()

    /**
     * true/false from Android's category. If the package is not visible to us (not launchable, e.g.
     * the launcher or system UI), it cannot be a game the user plays, so "not found" means false.
     * Any other failure is unknown (null).
     */
    private fun isCategoryGame(pkg: String?): Boolean? {
        if (pkg == null) return null
        return try {
            val info = context.packageManager.getApplicationInfo(pkg, 0)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                info.category == ApplicationInfo.CATEGORY_GAME
            } else {
                @Suppress("DEPRECATION")
                (info.flags and ApplicationInfo.FLAG_IS_GAME) != 0
            }
        } catch (e: PackageManager.NameNotFoundException) {
            false
        } catch (e: Exception) {
            null
        }
    }

    /** Heuristic (research.md #6): display is landscape AND media audio is playing. */
    private fun isFullscreenLandscapeVideo(): Boolean? = runCatching {
        val dm = context.getSystemService(Context.DISPLAY_SERVICE) as DisplayManager
        val rotation = dm.getDisplay(Display.DEFAULT_DISPLAY).rotation
        val landscape = rotation == Surface.ROTATION_90 || rotation == Surface.ROTATION_270
        val audio = context.getSystemService(Context.AUDIO_SERVICE) as AudioManager
        landscape && audio.isMusicActive
    }.getOrNull()

    private fun isInCall(): Boolean? = runCatching {
        val audio = context.getSystemService(Context.AUDIO_SERVICE) as AudioManager
        audio.mode == AudioManager.MODE_IN_CALL || audio.mode == AudioManager.MODE_IN_COMMUNICATION
    }.getOrNull()

    private fun isDnd(): Boolean? = runCatching {
        val nm = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        when (nm.currentInterruptionFilter) {
            NotificationManager.INTERRUPTION_FILTER_UNKNOWN -> null
            NotificationManager.INTERRUPTION_FILTER_ALL -> false
            else -> true
        }
    }.getOrNull()

    private fun hasOverlayPermission(): Boolean = Settings.canDrawOverlays(context)

    private fun hasNotificationPermission(): Boolean = runCatching {
        (context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager).areNotificationsEnabled()
    }.getOrDefault(false)

    @Suppress("DEPRECATION")
    private fun hasUsageAccess(): Boolean = runCatching {
        val ops = context.getSystemService(Context.APP_OPS_SERVICE) as AppOpsManager
        val mode = ops.checkOpNoThrow(AppOpsManager.OPSTR_GET_USAGE_STATS, Process.myUid(), context.packageName)
        if (mode == AppOpsManager.MODE_DEFAULT) {
            context.checkCallingOrSelfPermission(android.Manifest.permission.PACKAGE_USAGE_STATS) ==
                PackageManager.PERMISSION_GRANTED
        } else {
            mode == AppOpsManager.MODE_ALLOWED
        }
    }.getOrDefault(false)

    /** Opens a settings screen. Started from the application context, so no Activity is needed. */
    private fun openSettings(intent: Intent) {
        intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        context.startActivity(intent)
    }

    companion object {
        const val CHANNEL = "com.wijit/context_gate"
        private const val FOREGROUND_LOOKBACK_MS = 24L * 60 * 60 * 1000
    }
}
