import Foundation

enum TendiesDownloadService {
    static func wallpaperName(from urlString: String) -> String {
        String(urlString.split(separator: "/").last ?? "Unknown")
    }

    static func download(from url: URL) async throws -> URL {
        let (data, response) = try await URLSession.shared.data(from: url)
        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            throw URLError(.cannotConnectToHost)
        }

        let storeURL = try TendiesImportService.tendiesStoreURL()
        let destination = storeURL.appending(path: wallpaperName(from: url.absoluteString))

        if FileManager.default.fileExists(atPath: destination.path()) {
            try FileManager.default.removeItem(at: destination)
        }

        try data.write(to: destination)
        return destination
    }

    static func download(from urlString: String) async throws -> URL {
        guard let url = URL(string: urlString) else {
            throw URLError(.badURL)
        }
        return try await download(from: url)
    }
}
