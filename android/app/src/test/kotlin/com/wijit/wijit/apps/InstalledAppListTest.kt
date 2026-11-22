package com.wijit.wijit.apps

import com.wijit.wijit.contextgate.GameDetector
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class InstalledAppListTest {
    private val self = "com.wijit.wijit"

    private fun raw(pkg: String, label: String?, game: Boolean? = false) = RawApp(pkg, label, game)

    @Test
    fun sortsByNameIgnoringCase() {
        val list = InstalledAppList.build(
            listOf(raw("c", "calculator"), raw("a", "Zoom"), raw("b", "Alarm"), raw("d", "banking")),
            self,
        )
        assertEquals(listOf("Alarm", "banking", "calculator", "Zoom"), list.map { it.label })
    }

    @Test
    fun dropsWijitItself() {
        val list = InstalledAppList.build(listOf(raw(self, "WIJIT"), raw("x", "X")), self)
        assertEquals(listOf("x"), list.map { it.packageName })
    }

    @Test
    fun listsEachPackageOnce() {
        val list = InstalledAppList.build(listOf(raw("a", "Chat"), raw("a", "Chat (second entry)"), raw("b", "Maps")), self)
        assertEquals(listOf("a", "b"), list.map { it.packageName })
        assertEquals("Chat", list.first().label)
    }

    @Test
    fun anEmptyOrMissingNameFallsBackToThePackage() {
        val list = InstalledAppList.build(listOf(raw("com.no.name", null), raw("com.blank", "  ")), self)
        assertEquals(setOf("com.no.name", "com.blank"), list.map { it.label }.toSet())
    }

    @Test
    fun marksGamesByCategoryOrCuratedList() {
        val curated = GameDetector.curatedGamePackages.first()
        val list = InstalledAppList.build(
            listOf(
                raw("com.by.category", "Category Game", game = true),
                raw(curated, "Curated Game", game = false),
                raw("com.ordinary", "Ordinary", game = false),
            ),
            self,
        ).associateBy { it.packageName }
        assertTrue(list.getValue("com.by.category").isGameLikely == true)
        assertTrue(list.getValue(curated).isGameLikely == true)
        assertFalse(list.getValue("com.ordinary").isGameLikely == true)
        assertEquals(false, list.getValue("com.ordinary").isGameLikely)
    }

    @Test
    fun anUnreadableCategoryIsUnknownNotFalse() {
        val list = InstalledAppList.build(listOf(raw("com.unreadable", "Mystery", game = null)), self)
        assertNull(list.single().isGameLikely)
    }

    @Test
    fun emptyInputGivesAnEmptyList() {
        assertTrue(InstalledAppList.build(emptyList(), self).isEmpty())
    }
}
