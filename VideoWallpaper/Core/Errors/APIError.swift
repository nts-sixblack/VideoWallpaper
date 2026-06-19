import Foundation

enum APIError: LocalizedError {
    case connectionFailed
    case repoHashError
    case invalidResponse

    var errorDescription: String? {
        switch self {
        case .connectionFailed:
            String(localized: "Could not connect to the wallpaper server.")
        case .repoHashError:
            String(localized: "Could not resolve the wallpaper catalog version.")
        case .invalidResponse:
            String(localized: "Received an invalid response from the server.")
        }
    }
}
