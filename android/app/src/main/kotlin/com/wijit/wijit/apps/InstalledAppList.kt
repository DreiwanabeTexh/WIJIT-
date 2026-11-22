package com.wijit.wijit.apps

import com.wijit.wijit.contextgate.GameDetector

/** An app as Android reports it (before tidying). */
data class RawApp(val packageName: String, val label: String?, val isCategoryGame: Boolean?)

/** One entry of the list sent to Dart. */
data class AppEntry(val packageName: String, val label: String, val isGameLikely: Boolean?)

/**
 * Turns the raw launcher entries into the list for the Quiet Apps screen (spec 013): WIJIT itself removed,
 * one entry per package, an empty name replaced by the package, sorted by name ignoring case, and the
 * "likely a game" mark from the context gate's rule. Pure Kotlin, no Android classes, so it is unit tested.
 */
object InstalledAppList {
    fun build(raw: List<RawApp>, selfPackage: String): List<AppEntry> =
        raw.asSequence()
            .filter { it.packageName != selfPackage }
            .distinctBy { it.packageName }
            .map { app ->
                AppEntry(
                    packageName = app.packageName,
                    label = app.label?.takeIf { it.isNotBlank() } ?: app.packageName,
                    isGameLikely = GameDetector.isGameLikely(app.packageName, app.isCategoryGame),
                )
            }
            .sortedWith(compareBy({ it.label.lowercase() }, { it.packageName }))
            .toList()
}
