import Busq
import Foundation
import VideoWallpaperShared

enum DeviceDiscoveryService {
    static func fetchDevices() throws -> [ConnectedDevice] {
        let deviceInfos = try DeviceManager.getDeviceListExtended()
        let wiredUDIDs = Set(deviceInfos.filter { $0.connectionType == .usbmuxd }.map(\.udid))

        var results: [ConnectedDevice] = []

        for info in deviceInfos {
            if info.connectionType == .network, wiredUDIDs.contains(info.udid) {
                continue
            }

            let device = try info.createDevice()
            let client = try device.createLockdownClient()

            let name = (try? client.getValue(key: "DeviceName").string) ?? "Unknown Device"
            let productType = (try? client.getValue(key: "ProductType").string) ?? "iOS Device"
            let osVersion = (try? client.getValue(key: "ProductVersion").string) ?? "?"
            let connectionType = info.connectionType == .usbmuxd ? "USB" : "Network"

            results.append(
                ConnectedDevice(
                    id: info.udid,
                    name: name,
                    productType: productType,
                    osVersion: osVersion,
                    connectionType: connectionType
                )
            )
        }

        return results.sorted { lhs, rhs in
            if lhs.connectionType == rhs.connectionType {
                return lhs.name.localizedStandardCompare(rhs.name) == .orderedAscending
            }
            return lhs.connectionType == "USB"
        }
    }
}
