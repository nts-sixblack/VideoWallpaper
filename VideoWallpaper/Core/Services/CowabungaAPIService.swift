import Foundation

@Observable
@MainActor
final class CowabungaAPIService {
    private(set) var serverURL = ""
    private(set) var isReady = false

    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    func prepare() async {
        guard !isReady else { return }

        do {
            let hash = try await fetchCommitHash()
            serverURL = "https://raw.githubusercontent.com/SerStars/nugget-wallpapers/\(hash)/"
            isReady = true
        } catch {
            serverURL = ""
            isReady = false
        }
    }

    func fetchWallpapers(type: DownloadableWallpaper.WallpaperType) async throws -> [DownloadableWallpaper] {
        if !isReady {
            await prepare()
        }
        guard !serverURL.isEmpty, let url = URL(string: serverURL + "wallpapers-\(type.rawValue).json") else {
            throw APIError.connectionFailed
        }

        let (data, response) = try await session.data(from: url)
        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            throw APIError.connectionFailed
        }

        var wallpapers = try JSONDecoder().decode([DownloadableWallpaper].self, from: data)
        for index in wallpapers.indices {
            wallpapers[index].type = type
        }
        return wallpapers
    }

    func filterWallpapers(_ wallpapers: [DownloadableWallpaper], filter: WallpaperFilterType) -> [DownloadableWallpaper] {
        switch filter {
        case .newest:
            Array(wallpapers.reversed())
        case .random:
            wallpapers.shuffled()
        case .oldest:
            wallpapers
        }
    }

    func downloadURL(for wallpaper: DownloadableWallpaper) -> URL? {
        CowabungaURLBuilder.downloadURL(for: wallpaper, serverURL: serverURL)
    }

    func previewURL(for wallpaper: DownloadableWallpaper) -> URL? {
        CowabungaURLBuilder.previewURL(for: wallpaper, serverURL: serverURL)
    }

    private func fetchCommitHash() async throws -> String {
        guard let url = URL(string: "https://api.github.com/repos/SerStars/nugget-wallpapers/commits/main") else {
            throw APIError.repoHashError
        }

        let (data, response) = try await session.data(from: url)
        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            throw APIError.connectionFailed
        }

        guard
            let repoInfo = try JSONSerialization.jsonObject(with: data) as? [String: Any],
            let hash = repoInfo["sha"] as? String
        else {
            throw APIError.repoHashError
        }

        return hash
    }
}
