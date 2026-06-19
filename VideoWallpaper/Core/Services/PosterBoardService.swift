import Foundation
import ObjectiveC

enum PosterBoardService {
    static let shortcutURL = "https://www.icloud.com/shortcuts/a28d2c02ca11453cb5b8f91c12cfa692"
    static let wallpapersURL = "https://cowabun.ga/wallpapers"

    static func applyTendies(selectedTendies: [URL], appHash: String) throws {
        var extensionList: [String: [URL]] = [:]

        for url in selectedTendies {
            let unzippedDir = try TendiesImportService.unzipFile(at: url)
            guard let descriptors = try TendiesImportService.descriptorsFromTendie(unzippedDir) else {
                continue
            }
            extensionList.merge(descriptors) { first, second in first + second }
        }

        guard !extensionList.isEmpty else {
            throw ApplyError.noDescriptorsFound
        }

        defer {
            SymLinkService.cleanup()
        }

        for (extensionID, descriptorsList) in extensionList {
            _ = try SymLinkService.createDescriptorsSymlink(appHash: appHash, extensionID: extensionID)

            for descriptors in descriptorsList {
                for descr in try FileManager.default.contentsOfDirectory(
                    at: descriptors,
                    includingPropertiesForKeys: nil,
                    options: .skipsHiddenFiles
                ) where descr.lastPathComponent != "__MACOSX" {
                    try TendiesImportService.randomizeWallpaperID(at: descr)
                    let stagingURL = SymLinkService.documentsDirectory()
                        .appending(path: UUID().uuidString, directoryHint: .isDirectory)
                    try FileManager.default.moveItem(at: descr, to: stagingURL)
                    try FileManager.default.trashItem(at: stagingURL, resultingItemURL: nil)
                }
            }

            SymLinkService.cleanup()
        }

        for url in selectedTendies {
            try? FileManager.default.removeItem(
                at: SymLinkService.documentsDirectory().appending(path: "UnzipItems", directoryHint: .isDirectory)
            )
            try? FileManager.default.removeItem(at: SymLinkService.documentsDirectory().appending(path: url.lastPathComponent))
            try? FileManager.default.removeItem(
                at: SymLinkService.documentsDirectory().appending(path: url.deletingPathExtension().lastPathComponent)
            )
        }
    }

    static func clearCache() throws {
        SymLinkService.cleanup()
        let docDir = SymLinkService.documentsDirectory()
        let preservedNames: Set<String> = [SymLinkService.posterBoardHashFileName]

        for file in try FileManager.default.contentsOfDirectory(at: docDir, includingPropertiesForKeys: nil) {
            if !preservedNames.contains(file.lastPathComponent) {
                try FileManager.default.removeItem(at: file)
            }
        }
    }

    static func currentSystemLanguage() -> String? {
        UserDefaults.standard.stringArray(forKey: "AppleLanguages")?.first
    }

    static func setSystemLanguage(to language: String) -> Bool {
        let langManager: NSObject
        if #available(iOS 18.0, *) {
            guard let obj = objc_getClass("IPSettingsUtilities") as? NSObject else { return false }
            langManager = obj
        } else {
            guard let obj = objc_getClass("PSLanguageSelector") as? NSObject else { return false }
            langManager = obj
        }

        if let success = langManager.perform(Selector(("setLanguage:")), with: language) {
            return success != nil
        }

        return false
    }

    static func resetCollections() -> Result<Void, ResetCollectionsError> {
        guard let language = currentSystemLanguage() else {
            return .failure(.languageUnavailable)
        }

        guard setSystemLanguage(to: language) else {
            return .failure(.apiFailed(locale: language))
        }

        return .success(())
    }
}
