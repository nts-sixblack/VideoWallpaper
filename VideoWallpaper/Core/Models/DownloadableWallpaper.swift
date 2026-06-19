import Foundation

struct DownloadableWallpaper: Identifiable, Codable, Hashable {
    let id: String
    let name: String
    let description: String?
    let url: String
    let preview: String
    let authors: String?
    var type: WallpaperType?

    enum WallpaperType: String, Codable, CaseIterable {
        case custom
        case apple
        case template
    }

    enum CodingKeys: String, CodingKey {
        case name, description, url, preview, authors, type
    }

    init(
        name: String,
        description: String?,
        authors: String?,
        preview: String,
        url: String,
        type: WallpaperType? = nil
    ) {
        self.id = url
        self.name = name
        self.description = description
        self.authors = authors
        self.preview = preview
        self.url = url
        self.type = type
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        name = try container.decode(String.self, forKey: .name)
        description = try container.decodeIfPresent(String.self, forKey: .description)
        url = try container.decode(String.self, forKey: .url)
        preview = try container.decode(String.self, forKey: .preview)
        authors = try container.decodeIfPresent(String.self, forKey: .authors)
        type = try container.decodeIfPresent(WallpaperType.self, forKey: .type)
        id = url
    }

    var previewIsGIF: Bool {
        preview.lowercased().hasSuffix(".gif")
    }
}

enum WallpaperFilterType: String, CaseIterable {
    case random = "Random"
    case newest = "Newest"
    case oldest = "Oldest"
}
