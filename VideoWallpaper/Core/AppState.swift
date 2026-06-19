import Foundation
import SwiftUI
import UniformTypeIdentifiers

@Observable
@MainActor
final class AppState {
    var selectedTendies: [URL] = []
    var isApplying = false
    var applyStatusMessage = ""
    var alertTitle: String?
    var alertMessage: String?
    var showAlert = false
    var showApplySuccess = false

    let cowabungaAPI = CowabungaAPIService()

    static let tendiesContentType = UTType(filenameExtension: "tendies", conformingTo: .data)
        ?? .data

    var canApply: Bool {
        !selectedTendies.isEmpty && !isApplying
    }

    func importTendies(from url: URL) {
        guard selectedTendies.count < TendiesImportService.maxTendies else {
            presentAlert(
                title: String(localized: "Max Tendies Reached"),
                message: String(localized: "You can only apply \(TendiesImportService.maxTendies) descriptors.")
            )
            return
        }

        do {
            let copiedURL = try TendiesImportService.copyTendies(from: url)
            selectedTendies.append(copiedURL)
        } catch {
            presentAlert(
                title: String(localized: "Failed to import tendies"),
                message: error.localizedDescription
            )
        }
    }

    func importTendies(from urls: [URL]) {
        for url in urls {
            importTendies(from: url)
        }
    }

    func removeTendies(at offsets: IndexSet) {
        selectedTendies.remove(atOffsets: offsets)
    }

    func applyWallpapers(appHash: String) {
        guard !appHash.isEmpty else {
            presentAlert(
                title: String(localized: "Missing App Hash"),
                message: String(localized: "Enter your PosterBoard app hash in Settings.")
            )
            return
        }

        guard !selectedTendies.isEmpty else { return }

        isApplying = true
        applyStatusMessage = String(localized: "Extracting tendies...")

        let tendies = selectedTendies

        Task.detached(priority: .userInitiated) {
            do {
                try PosterBoardService.applyTendies(selectedTendies: tendies, appHash: appHash)
                try? FileManager.default.removeItem(at: try TendiesImportService.tendiesStoreURL())

                await MainActor.run {
                    self.selectedTendies.removeAll()
                    self.isApplying = false
                    self.showApplySuccess = true
                }
            } catch let error as CocoaError where error.code == .fileWriteFileExists {
                await MainActor.run {
                    self.isApplying = false
                    self.presentAlert(
                        title: String(localized: "Apply Failed"),
                        message: ApplyError.collectionsNeedsReset.localizedDescription
                    )
                }
            } catch let error as CocoaError where error.code == .fileWriteUnknown {
                await MainActor.run {
                    self.isApplying = false
                    self.presentAlert(
                        title: String(localized: "Apply Failed"),
                        message: ApplyError.wrongAppHash.localizedDescription
                    )
                }
            } catch {
                await MainActor.run {
                    self.isApplying = false
                    self.presentAlert(
                        title: String(localized: "Apply Failed"),
                        message: error.localizedDescription
                    )
                }
            }
        }
    }

    func downloadTendies(from url: URL) async {
        guard selectedTendies.count < TendiesImportService.maxTendies else {
            presentAlert(
                title: String(localized: "Max Tendies Reached"),
                message: String(localized: "You can only apply \(TendiesImportService.maxTendies) descriptors.")
            )
            return
        }

        do {
            let downloadedURL = try await TendiesDownloadService.download(from: url)
            selectedTendies.append(downloadedURL)
            presentAlert(
                title: String(localized: "Successfully downloaded wallpaper!"),
                message: String(localized: "Your downloaded .tendies will be on the Home page.")
            )
        } catch {
            presentAlert(
                title: String(localized: "Could not download wallpaper!"),
                message: error.localizedDescription
            )
        }
    }

    func handleDeepLink(_ url: URL) async {
        if url.absoluteString.hasPrefix("videowallpaper://download") {
            guard
                let components = URLComponents(url: url, resolvingAgainstBaseURL: false),
                let downloadURLString = components.queryItems?.first(where: { $0.name == "url" })?.value,
                let downloadURL = URL(string: downloadURLString),
                downloadURLString.hasSuffix(".tendies")
            else {
                presentAlert(
                    title: String(localized: "Invalid Download"),
                    message: String(localized: "Only .tendies files can be downloaded!")
                )
                return
            }

            await downloadTendies(from: downloadURL)
        }
    }

    func presentAlert(title: String, message: String) {
        alertTitle = title
        alertMessage = message
        showAlert = true
    }

    func resetCollections() -> Result<Void, ResetCollectionsError> {
        PosterBoardService.resetCollections()
    }
}
