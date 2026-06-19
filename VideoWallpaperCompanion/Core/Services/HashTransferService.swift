import Busq
import Foundation
import VideoWallpaperShared

enum HashTransferService {
    static func sendPosterBoardHash(udid: String, hash: String) throws {
        let device = try openDevice(udid: udid)
        let bundleID = try resolveCompanionBundleID(device: device)
        let remotePath = "Documents/\(CompanionConstants.posterBoardHashFileName)"
        let payload = Data(hash.trimmingCharacters(in: .whitespacesAndNewlines).utf8)

        try HouseArrestClient.startService(device: device, label: "VideoWallpaperCompanion") { houseArrest in
            try houseArrest.sendCommand(command: "VendDocuments", appid: bundleID)
            _ = try houseArrest.getResult()

            let conduit = try FileConduit(houseArrest: houseArrest)
            try writeFile(conduit: conduit, remotePath: remotePath, data: payload)
        }
    }

    private static func resolveCompanionBundleID(device: Device) throws -> String {
        let client = try device.createLockdownClient()
        let proxy = try client.createInstallationProxy(escrow: false)
        let userApps = try proxy.getAppList(type: .user)

        if let installed = userApps.first(where: { $0.CFBundleIdentifier == CompanionConstants.iosBundleID }),
           let bundleID = installed.CFBundleIdentifier {
            return bundleID
        }

        if let installed = userApps.first(where: { $0.CFBundleExecutable == CompanionConstants.iosExecutableName }),
           let bundleID = installed.CFBundleIdentifier {
            return bundleID
        }

        if let liveContainer = userApps.first(where: { $0.CFBundleExecutable == CompanionConstants.liveContainerExecutableName }),
           let bundleID = liveContainer.CFBundleIdentifier {
            return bundleID
        }

        throw CompanionServiceError.companionAppNotFound
    }

    private static func writeFile(conduit: FileConduit, remotePath: String, data: Data) throws {
        if (try? conduit.removeFile(path: remotePath)) != nil {
            // Best effort: overwrite existing hash file.
        }

        let handle = try conduit.fileOpen(filename: remotePath, fileMode: .wrOnly)
        defer { try? conduit.fileClose(handle: handle) }
        _ = try conduit.fileWrite(handle: handle, data: data)
    }

    private static func openDevice(udid: String) throws -> Device {
        let infos = try DeviceManager.getDeviceListExtended()
        guard let info = infos.first(where: { $0.udid == udid }) else {
            throw CompanionServiceError.noDeviceSelected
        }
        return try info.createDevice()
    }
}
