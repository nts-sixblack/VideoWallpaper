import Busq
import Foundation
import VideoWallpaperShared

enum AppHashService {
    static func fetchPosterBoardHash(udid: String) throws -> PosterBoardHashes {
        let device = try openDevice(udid: udid)
        let client = try device.createLockdownClient()
        let proxy = try client.createInstallationProxy(escrow: false)
        let apps = try proxy.getAppList(type: .any)

        guard let posterBoardApp = apps.first(where: { $0.CFBundleIdentifier == CompanionConstants.posterBoardBundleID }) else {
            throw CompanionServiceError.posterBoardNotFound
        }

        guard let containerPath = posterBoardApp.dict["Container"]?.string,
              let uuid = ContainerPathParsing.containerUUID(from: containerPath) else {
            let path = posterBoardApp.dict["Container"]?.string ?? "missing"
            throw CompanionServiceError.invalidContainerPath(path)
        }

        return PosterBoardHashes(posterBoard: uuid)
    }

    private static func openDevice(udid: String) throws -> Device {
        let infos = try DeviceManager.getDeviceListExtended()
        guard let info = infos.first(where: { $0.udid == udid }) else {
            throw CompanionServiceError.noDeviceSelected
        }
        return try info.createDevice()
    }
}
