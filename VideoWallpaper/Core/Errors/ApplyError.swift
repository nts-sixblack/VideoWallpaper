import Foundation

enum ApplyError: LocalizedError {
    case maxTendiesReached(limit: Int)
    case missingAppHash
    case invalidTendiesFile
    case noDescriptorsFound
    case symlinkFailed
    case collectionsNeedsReset
    case wrongAppHash
    case applyFailed(underlying: Error)

    var errorDescription: String? {
        switch self {
        case .maxTendiesReached(let limit):
            String(localized: "You can only apply \(limit) descriptors.")
        case .missingAppHash:
            String(localized: "Enter your PosterBoard app hash in Settings.")
        case .invalidTendiesFile:
            String(localized: "The selected file is not a valid .tendies archive.")
        case .noDescriptorsFound:
            String(localized: "No wallpaper descriptors were found in the archive.")
        case .symlinkFailed:
            String(localized: "Failed to create symlink for wallpaper installation.")
        case .collectionsNeedsReset:
            String(localized: "The folder is improperly set up. Please tap \"Reset Collections\" and try again.")
        case .wrongAppHash:
            String(localized: "Your app hash is incorrect. Please set it again.")
        case .applyFailed(let underlying):
            underlying.localizedDescription
        }
    }
}
