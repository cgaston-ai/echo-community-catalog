package dev.brahmkshatriya.echo.app.extensions

import dev.brahmkshatriya.echo.manifest.EchoRuntimeKind
import dev.brahmkshatriya.echo.manifest.validateSafeExtensionIdentifier
import echo.client.generated.resources.Res
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.Json

@Serializable
internal data class CommunityExtensionCatalogDocument(
    val sourceDescription: String,
    val extensions: List<CommunityExtensionListing>,
)

@Serializable
internal data class CommunityExtensionListing(
    val id: String,
    val type: String,
    val name: String,
    val subtitle: String,
    val iconUrl: String,
    val url: String,
    val updateUrl: String,
) {
    fun toAvailableExtension(): AvailableExtension = AvailableExtension(
        id = id,
        packageId = id,
        name = name,
        description = subtitle,
        version = "latest",
        versionCode = 0,
        runtime = EchoRuntimeKind.Native,
        capabilities = extensionCapabilitiesForCategory(type),
        repositoryName = "Community catalog",
        sourceUrl = normalizeCommunityHomepageUrl(url),
        iconPath = iconUrl,
        tags = listOf("extensions", "extension", type),
        updateUrl = updateUrl,
    )
}

private fun normalizeCommunityHomepageUrl(value: String): String =
    if (value.startsWith("https://") || value.startsWith("http://")) {
        value
    } else {
        "https://github.com/$value"
    }

internal object CommunityExtensionCatalog {
    private val json = Json { ignoreUnknownKeys = true }
    private var cachedListings: List<AvailableExtension>? = null

    suspend fun load(): List<AvailableExtension> {
        cachedListings?.let { return it }
        val document = parse(Res.readBytes("files/community_extensions.json").decodeToString())
        return document.extensions
            .map(CommunityExtensionListing::toAvailableExtension)
            .also { cachedListings = it }
    }

    internal fun parse(source: String): CommunityExtensionCatalogDocument {
        val document = json.decodeFromString<CommunityExtensionCatalogDocument>(source)
        require(document.sourceDescription.isNotBlank()) {
            "Community extension catalog must document its source"
        }
        require(document.extensions.map { it.id }.distinct().size == document.extensions.size) {
            "Community extension catalog contains duplicate IDs"
        }
        document.extensions.forEach { entry ->
            validateSafeExtensionIdentifier(entry.id, "catalog extension ID")
            require(entry.name.isNotBlank() && entry.subtitle.isNotBlank()) {
                "Catalog extension '${entry.id}' must include a name and description"
            }
            requireHttpUrl(entry.iconUrl, "icon URL", entry.id)
            requireHomepageUrl(entry.url, entry.id)
            requireHttpUrl(entry.updateUrl, "update URL", entry.id)
        }
        return document
    }

    private fun requireHttpUrl(value: String, label: String, id: String) {
        require(value.startsWith("https://") || value.startsWith("http://")) {
            "Catalog extension '$id' has an invalid $label"
        }
    }

    private fun requireHomepageUrl(value: String, id: String) {
        val isHttpUrl = value.startsWith("https://") || value.startsWith("http://")
        val isGitHubRepository = Regex("^[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$").matches(value)
        require(isHttpUrl || isGitHubRepository) {
            "Catalog extension '$id' has an invalid homepage URL"
        }
    }

}
