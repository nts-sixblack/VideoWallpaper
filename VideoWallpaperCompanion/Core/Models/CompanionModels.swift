import Foundation

struct ConnectedDevice: Identifiable, Hashable, Sendable {
    let id: String
    let name: String
    let productType: String
    let osVersion: String
    let connectionType: String

    var displaySubtitle: String {
        "\(productType) · iOS \(osVersion) · \(connectionType)"
    }
}

struct PosterBoardHashes: Sendable {
    let posterBoard: String
}

enum CompanionServiceError: LocalizedError {
    case noDeviceSelected
    case posterBoardNotFound
    case companionAppNotFound
    case invalidContainerPath(String)
    case pairingRequired
    case transferFailed(String)

    var errorDescription: String? {
        switch self {
        case .noDeviceSelected:
            "Select a connected device first."
        case .posterBoardNotFound:
            "PosterBoard is not installed on this device."
        case .companionAppNotFound:
            "VideoWallpaper is not installed on this device. Install the iOS app first."
        case .invalidContainerPath(let path):
            "Could not parse PosterBoard container path: \(path)"
        case .pairingRequired:
            "Unlock your device and tap Trust on the pairing prompt, then refresh the device list."
        case .transferFailed(let details):
            "Failed to send hash to VideoWallpaper: \(details)"
        }
    }
}
