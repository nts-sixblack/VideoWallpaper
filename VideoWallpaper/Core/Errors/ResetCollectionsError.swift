import Foundation

enum ResetCollectionsError: LocalizedError {
    case languageUnavailable
    case apiFailed(locale: String)

    var errorDescription: String? {
        switch self {
        case .languageUnavailable:
            String(localized: "Could not read the current system language.")
        case .apiFailed(let locale):
            String(localized: "The API failed to call correctly.\nSystem Locale Code: \(locale)")
        }
    }
}
