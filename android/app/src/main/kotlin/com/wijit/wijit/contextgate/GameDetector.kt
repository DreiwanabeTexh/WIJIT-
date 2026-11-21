package com.wijit.wijit.contextgate

/**
 * Decides the "is a game likely in the foreground" FACT (not whether to suppress anything).
 * Pure Kotlin, no Android classes, so it is unit tested with `./gradlew test`.
 *
 * Lead's decision (spec 004, 2026-11-21): a game is "likely" when Android labels the app as a game
 * OR its package is on the curated list below. Extend the list after the campus beta.
 */
object GameDetector {
    val curatedGamePackages: Set<String> = setOf(
        "com.mobile.legends",                    // Mobile Legends: Bang Bang
        "com.tencent.ig",                        // PUBG Mobile
        "com.activision.callofduty.shooter",     // Call of Duty: Mobile
        "com.dts.freefireth",                    // Free Fire
        "com.miHoYo.GenshinImpact",              // Genshin Impact
        "com.HoYoverse.hkrpgoversea",            // Honkai: Star Rail
        "com.roblox.client",                     // Roblox
        "com.mojang.minecraftpe",                // Minecraft
        "com.riotgames.league.wildrift",         // League of Legends: Wild Rift
        "com.supercell.clashofclans",            // Clash of Clans
        "com.supercell.clashroyale",             // Clash Royale
        "com.innersloth.spacemafia",             // Among Us
        "com.king.candycrushsaga",               // Candy Crush Saga
    )

    /**
     * @param packageName foreground package, or null if unknown.
     * @param isCategoryGame whether Android's category says "game", or null if it could not be read.
     * @return true/false when determined, null when it cannot be determined (never a guessed "false").
     */
    fun isGameLikely(packageName: String?, isCategoryGame: Boolean?): Boolean? {
        if (packageName == null) return null
        if (isCategoryGame == true || packageName in curatedGamePackages) return true
        return if (isCategoryGame == null) null else false
    }
}
