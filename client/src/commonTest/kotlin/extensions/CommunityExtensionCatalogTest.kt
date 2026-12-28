package dev.brahmkshatriya.echo.app.extensions

import dev.brahmkshatriya.echo.app.ui.extensions.ExtensionFilterContext
import dev.brahmkshatriya.echo.app.ui.extensions.matchesAvailableExtensionQuery
import dev.brahmkshatriya.echo.app.ui.extensions.parseExtensionSearchQuery
import dev.brahmkshatriya.echo.models.Capability
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertTrue

class CommunityExtensionCatalogTest {
    @Test
    fun parsesMetadataAndMakesCatalogEntriesSearchable() {
        val document = CommunityExtensionCatalog.parse(
            """
                {
                  "sourceDescription": "Collected from a GitHub repository JSON catalog.",
                  "extensions": [{
                    "id": "sample_music",
                    "type": "music",
                    "name": "Sample Music",
                    "subtitle": "Play sample music on Echo",
                    "iconUrl": "https://example.com/icon.png",
                    "url": "example/sample-music",
                    "updateUrl": "https://api.github.com/repos/example/sample-music/releases/latest"
                  }]
                }
            """.trimIndent(),
        )
        val available = document.extensions.single().toAvailableExtension()

        assertEquals("https://github.com/example/sample-music", available.sourceUrl)
        assertEquals(
            "https://api.github.com/repos/example/sample-music/releases/latest",
            available.updateUrl,
        )
        assertTrue(Capability.TrackStream in available.capabilities)
        assertTrue(
            matchesAvailableExtensionQuery(
                extension = available,
                query = parseExtensionSearchQuery("extensions"),
                context = ExtensionFilterContext(availableUpdates = emptyMap()),
            ),
        )
    }

    @Test
    fun rejectsDuplicateIdsAndNonHttpUpdateUrls() {
        val duplicateIdDocument =
            """{"sourceDescription":"GitHub repository JSON catalog","extensions":[""" +
                entry("same", "https://api.github.com/releases/latest") + "," +
                entry("same", "https://api.github.com/releases/latest") + "]}"
        assertFailsWith<IllegalArgumentException> {
            CommunityExtensionCatalog.parse(duplicateIdDocument)
        }

        assertFailsWith<IllegalArgumentException> {
            CommunityExtensionCatalog.parse(catalogJson(entry("sample", "not-a-url")))
        }
    }

    private fun catalogJson(entry: String): String =
        """{"sourceDescription":"GitHub repository JSON catalog","extensions":[$entry]}"""

    private fun entry(id: String, updateUrl: String): String =
        """{"id":"$id","type":"lyrics","name":"Sample","subtitle":"Lyrics","iconUrl":"https://example.com/icon.png","url":"https://example.com","updateUrl":"$updateUrl"}"""
}
