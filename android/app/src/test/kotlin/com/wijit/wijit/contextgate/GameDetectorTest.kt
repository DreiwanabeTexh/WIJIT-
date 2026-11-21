package com.wijit.wijit.contextgate

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class GameDetectorTest {
    @Test
    fun appWithGameCategoryIsAGame() {
        assertEquals(true, GameDetector.isGameLikely("com.unknown.game", isCategoryGame = true))
    }

    @Test
    fun curatedPackageIsAGameEvenWhenCategoryIsNotGame() {
        val curated = GameDetector.curatedGamePackages.first()
        assertEquals(true, GameDetector.isGameLikely(curated, isCategoryGame = false))
    }

    @Test
    fun curatedPackageIsAGameEvenWhenCategoryIsUnknown() {
        val curated = GameDetector.curatedGamePackages.first()
        assertEquals(true, GameDetector.isGameLikely(curated, isCategoryGame = null))
    }

    @Test
    fun ordinaryAppIsNotAGame() {
        assertEquals(false, GameDetector.isGameLikely("com.android.settings", isCategoryGame = false))
    }

    @Test
    fun unknownCategoryOnAnUnlistedAppIsUnavailableNotFalse() {
        assertNull(GameDetector.isGameLikely("com.some.app", isCategoryGame = null))
    }

    @Test
    fun noForegroundPackageIsUnavailable() {
        assertNull(GameDetector.isGameLikely(null, isCategoryGame = true))
    }

    @Test
    fun curatedListIsNotEmpty() {
        assertTrue(GameDetector.curatedGamePackages.isNotEmpty())
    }
}
