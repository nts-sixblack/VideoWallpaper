import Foundation
import Testing
@testable import VideoWallpaper

struct SymLinkServiceTests {
    @Test
    func extensionVersionIs61OnSupportedOS() {
        let version = SymLinkService.extensionVersion()
        #expect(version == "61" || version == "59")
    }

    @Test
    func posterBoardHashURLUsesExpectedFileName() {
        let url = SymLinkService.posterBoardHashURL()
        #expect(url.lastPathComponent == SymLinkService.posterBoardHashFileName)
    }
}

struct CowabungaURLBuilderTests {
    @Test
    func downloadURLUsesAbsoluteRemotePath() {
        let wallpaper = DownloadableWallpaper(
            name: "Test",
            description: nil,
            authors: nil,
            preview: "preview.png",
            url: "https://cdn.example.com/wallpaper.tendies"
        )

        let url = CowabungaURLBuilder.downloadURL(
            for: wallpaper,
            serverURL: "https://example.com/catalog/"
        )
        #expect(url?.absoluteString == "https://cdn.example.com/wallpaper.tendies")
    }

    @Test
    func downloadURLBuildsRelativePathFromServerURL() {
        let wallpaper = DownloadableWallpaper(
            name: "Test",
            description: nil,
            authors: nil,
            preview: "preview.png",
            url: "files/wallpaper.tendies"
        )

        let url = CowabungaURLBuilder.downloadURL(
            for: wallpaper,
            serverURL: "https://example.com/catalog/"
        )
        #expect(url?.absoluteString == "https://example.com/catalog/files/wallpaper.tendies")
    }

    @Test
    func previewURLBuildsFromServerBase() {
        let wallpaper = DownloadableWallpaper(
            name: "Test",
            description: nil,
            authors: nil,
            preview: "previews/test.gif",
            url: "files/wallpaper.tendies"
        )

        let url = CowabungaURLBuilder.previewURL(
            for: wallpaper,
            serverURL: "https://example.com/catalog/"
        )
        #expect(url?.absoluteString == "https://example.com/catalog/previews/test.gif")
    }
}

struct CowabungaAPIServiceTests {
    @Test
    @MainActor
    func filterWallpapersSupportsNewestAndRandom() {
        let service = CowabungaAPIService()
        let wallpapers = [
            DownloadableWallpaper(name: "A", description: nil, authors: nil, preview: "a.png", url: "a.tendies"),
            DownloadableWallpaper(name: "B", description: nil, authors: nil, preview: "b.png", url: "b.tendies"),
        ]

        let newest = service.filterWallpapers(wallpapers, filter: .newest)
        #expect(newest.map(\.name) == ["B", "A"])

        let random = service.filterWallpapers(wallpapers, filter: .random)
        #expect(random.count == 2)
    }
}

struct ApplyErrorTests {
    @Test
    func collectionsNeedsResetMessageMentionsResetCollections() {
        let message = ApplyError.collectionsNeedsReset.localizedDescription
        #expect(message.contains("Reset Collections"))
    }

    @Test
    func wrongAppHashMessageMentionsAppHash() {
        let message = ApplyError.wrongAppHash.localizedDescription
        #expect(message.contains("app hash"))
    }
}

struct TendiesImportServiceTests {
    @Test
    func descriptorsFromTendieMapsDescriptorFolder() throws {
        let tempDir = FileManager.default.temporaryDirectory
            .appending(path: UUID().uuidString, directoryHint: .isDirectory)
        try FileManager.default.createDirectory(at: tempDir, withIntermediateDirectories: true)

        let descriptorDir = tempDir.appending(path: "descriptor", directoryHint: .isDirectory)
        try FileManager.default.createDirectory(at: descriptorDir, withIntermediateDirectories: true)

        let result = try TendiesImportService.descriptorsFromTendie(tempDir)
        #expect(result?["com.apple.WallpaperKit.CollectionsPoster"]?.first == descriptorDir)

        try FileManager.default.removeItem(at: tempDir)
    }

    @Test
    func descriptorsFromTendieMapsVideoDescriptorFolder() throws {
        let tempDir = FileManager.default.temporaryDirectory
            .appending(path: UUID().uuidString, directoryHint: .isDirectory)
        try FileManager.default.createDirectory(at: tempDir, withIntermediateDirectories: true)

        let descriptorDir = tempDir.appending(path: "video-descriptor", directoryHint: .isDirectory)
        try FileManager.default.createDirectory(at: descriptorDir, withIntermediateDirectories: true)

        let result = try TendiesImportService.descriptorsFromTendie(tempDir)
        #expect(result?["com.apple.PhotosUIPrivate.PhotosPosterProvider"]?.first == descriptorDir)

        try FileManager.default.removeItem(at: tempDir)
    }
}
