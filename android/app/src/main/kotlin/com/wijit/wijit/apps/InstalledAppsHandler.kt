package com.wijit.wijit.apps

import android.content.Context
import android.content.Intent
import android.content.pm.ApplicationInfo
import android.os.Build
import android.os.Handler
import android.os.Looper
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.Callable
import java.util.concurrent.Executors
import kotlin.concurrent.thread

/**
 * Channel `com.wijit/apps` (spec 013): the apps the user can open, for the Quiet Apps screen. It only reports
 * the list (read on demand, never stored or sent). Built off the main thread so the screen does not freeze.
 * Uses the launcher-intent visibility rule from spec 004, so no broad "see all apps" permission is needed.
 */
class InstalledAppsHandler(private val context: Context) : MethodChannel.MethodCallHandler {
    private var channel: MethodChannel? = null

    fun register(messenger: BinaryMessenger) {
        channel = MethodChannel(messenger, CHANNEL).also { it.setMethodCallHandler(this) }
    }

    fun unregister() {
        channel?.setMethodCallHandler(null)
        channel = null
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        if (call.method != "launchableApps") {
            result.notImplemented()
            return
        }
        val main = Handler(Looper.getMainLooper())
        thread(name = "wijit-installed-apps") {
            val reply = runCatching { build() }
            main.post {
                reply.fold(
                    onSuccess = { result.success(it) },
                    onFailure = { result.error("apps_failed", it.message, null) },
                )
            }
        }
    }

    private fun build(): List<Map<String, Any?>> {
        val pm = context.packageManager
        val launcher = Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_LAUNCHER)
        val infos = pm.queryIntentActivities(launcher, 0)
        // Reading each app's name is the slow part, so read them a few at a time.
        val pool = Executors.newFixedThreadPool(LABEL_THREADS)
        val raw = try {
            pool.invokeAll(
                infos.map { info ->
                    Callable {
                        RawApp(
                            packageName = info.activityInfo.packageName,
                            label = runCatching { info.loadLabel(pm)?.toString() }.getOrNull(),
                            isCategoryGame = isCategoryGame(info.activityInfo.applicationInfo),
                        )
                    }
                }
            ).map { it.get() }
        } finally {
            pool.shutdown()
        }
        return InstalledAppList.build(raw, context.packageName).map {
            mapOf("packageName" to it.packageName, "label" to it.label, "isGameLikely" to it.isGameLikely)
        }
    }

    @Suppress("DEPRECATION")
    private fun isCategoryGame(info: ApplicationInfo): Boolean? = runCatching {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            info.category == ApplicationInfo.CATEGORY_GAME
        } else {
            (info.flags and ApplicationInfo.FLAG_IS_GAME) != 0
        }
    }.getOrNull()

    companion object {
        const val CHANNEL = "com.wijit/apps"
        private const val LABEL_THREADS = 4
    }
}
