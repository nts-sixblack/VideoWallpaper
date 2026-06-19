import AppKit
import Busq
import Foundation
import Observation

@MainActor
@Observable
final class CompanionViewModel {
    var devices: [ConnectedDevice] = []
    var selectedDeviceID: String?
    var posterBoardHash: String?
    var statusMessage: String?
    var errorMessage: String?
    var isRefreshing = false
    var isLoadingHash = false
    var isSendingHash = false

    private var refreshTask: Task<Void, Never>?

    var selectedDevice: ConnectedDevice? {
        guard let selectedDeviceID else { return nil }
        return devices.first { $0.id == selectedDeviceID }
    }

    func startAutoRefresh() {
        refreshTask?.cancel()
        refreshTask = Task {
            while !Task.isCancelled {
                await refreshDevices()
                try? await Task.sleep(for: .seconds(3))
            }
        }
    }

    func stopAutoRefresh() {
        refreshTask?.cancel()
        refreshTask = nil
    }

    func refreshDevices() async {
        guard !isRefreshing else { return }
        isRefreshing = true
        errorMessage = nil

        let result = await Task.detached(priority: .userInitiated) {
            Result { try DeviceDiscoveryService.fetchDevices() }
        }.value

        switch result {
        case .success(let fetched):
            devices = fetched
            if let selectedDeviceID, !fetched.contains(where: { $0.id == selectedDeviceID }) {
                self.selectedDeviceID = fetched.first?.id
                posterBoardHash = nil
            } else if selectedDeviceID == nil {
                selectedDeviceID = fetched.first?.id
            }
            if fetched.isEmpty {
                statusMessage = "Connect an iPhone or iPad via USB and trust this Mac."
            } else {
                statusMessage = nil
            }
        case .failure(let error):
            devices = []
            selectedDeviceID = nil
            posterBoardHash = nil
            errorMessage = friendlyMessage(for: error)
        }

        isRefreshing = false

        if posterBoardHash == nil, selectedDeviceID != nil {
            await loadPosterBoardHash()
        }
    }

    func loadPosterBoardHash() async {
        guard let udid = selectedDeviceID else { return }
        guard !isLoadingHash else { return }

        isLoadingHash = true
        errorMessage = nil

        let result = await Task.detached(priority: .userInitiated) {
            Result { try AppHashService.fetchPosterBoardHash(udid: udid) }
        }.value

        switch result {
        case .success(let hashes):
            posterBoardHash = hashes.posterBoard
            statusMessage = "Hash ready. Tap Send after starting Detect on the iOS app."
        case .failure(let error):
            posterBoardHash = nil
            errorMessage = friendlyMessage(for: error)
        }

        isLoadingHash = false
    }

    func sendHashToDevice() async {
        guard let udid = selectedDeviceID, let hash = posterBoardHash else { return }
        guard !isSendingHash else { return }

        isSendingHash = true
        errorMessage = nil
        statusMessage = "Sending hash to VideoWallpaper..."

        let result = await Task.detached(priority: .userInitiated) {
            Result { try HashTransferService.sendPosterBoardHash(udid: udid, hash: hash) }
        }.value

        switch result {
        case .success:
            statusMessage = "Hash sent. Open VideoWallpaper → Settings → Detect on your device."
        case .failure(let error):
            errorMessage = friendlyMessage(for: error)
            statusMessage = nil
        }

        isSendingHash = false
    }

    func copyHashToClipboard() {
        guard let posterBoardHash else { return }
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(posterBoardHash, forType: .string)
        statusMessage = "PosterBoard hash copied to the clipboard."
    }

    private func friendlyMessage(for error: Error) -> String {
        if let lockdownError = error as? LockdownError {
            switch lockdownError {
            case .pairingDialogResponsePending, .passwordProtected:
                return CompanionServiceError.pairingRequired.errorDescription ?? error.localizedDescription
            default:
                break
            }
        }

        if let serviceError = error as? CompanionServiceError {
            return serviceError.localizedDescription
        }

        return error.localizedDescription
    }
}
