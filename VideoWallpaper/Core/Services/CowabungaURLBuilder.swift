import Foundation

enum CowabungaURLBuilder {
    static func downloadURL(for wallpaper: DownloadableWallpaper, serverURL: String) -> URL? {
        if wallpaper.url.hasPrefix("https://") {
            return URL(string: wallpaper.url)
        }
        guard !serverURL.isEmpty else { return nil }
        return URL(string: serverURL + wallpaper.url)
    }

    static func previewURL(for wallpaper: DownloadableWallpaper, serverURL: String) -> URL? {
        guard !serverURL.isEmpty else { return nil }
        return URL(string: serverURL + wallpaper.preview)
    }
}
