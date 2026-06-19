import Foundation
import ZIPFoundation

enum TendiesImportService {
    static let maxTendies = 10
    static let tendiesStoreFolderName = "TendiesStore"

    static func tendiesStoreURL() throws -> URL {
        let storeURL = SymLinkService.documentsDirectory()
            .appending(path: tendiesStoreFolderName, directoryHint: .isDirectory)

        if !FileManager.default.fileExists(atPath: storeURL.path()) {
            try FileManager.default.createDirectory(at: storeURL, withIntermediateDirectories: true)
        }

        return storeURL
    }

    static func copyTendies(from sourceURL: URL) throws -> URL {
        let accessing = sourceURL.startAccessingSecurityScopedResource()
        defer {
            if accessing {
                sourceURL.stopAccessingSecurityScopedResource()
            }
        }

        let destination = try tendiesStoreURL().appending(path: sourceURL.lastPathComponent)
        if FileManager.default.fileExists(atPath: destination.path()) {
            try FileManager.default.removeItem(at: destination)
        }
        try FileManager.default.copyItem(at: sourceURL, to: destination)
        return destination
    }

    static func unzipFile(at url: URL) throws -> URL {
        let fileName = url.deletingPathExtension().lastPathComponent
        let normalizedFileName = fileName.replacingOccurrences(
            of: "[ %20]",
            with: "_",
            options: .regularExpression
        )
        let fileData = try Data(contentsOf: url)

        let path = SymLinkService.documentsDirectory()
            .appending(path: "UnzipItems", directoryHint: .isDirectory)
            .appending(path: UUID().uuidString, directoryHint: .isDirectory)

        if !FileManager.default.fileExists(atPath: path.path()) {
            try FileManager.default.createDirectory(at: path, withIntermediateDirectories: true)
        }

        let existingFiles = try FileManager.default.contentsOfDirectory(
            at: path,
            includingPropertiesForKeys: nil,
            options: .skipsHiddenFiles
        )
        for fileURL in existingFiles {
            try FileManager.default.removeItem(at: fileURL)
        }

        let zipURL = path.appending(path: normalizedFileName)
        try fileData.write(to: zipURL, options: .atomic)

        let destinationURL = path.appending(path: "directory", directoryHint: .isDirectory)
        try FileManager.default.unzipItem(at: zipURL, to: destinationURL)
        return destinationURL
    }

    static func descriptorsFromTendie(_ url: URL) throws -> [String: [URL]]? {
        let extVer = SymLinkService.extensionVersion()

        for dir in try FileManager.default.contentsOfDirectory(
            at: url,
            includingPropertiesForKeys: nil,
            options: .skipsHiddenFiles
        ) {
            let fileName = dir.lastPathComponent.lowercased()

            if fileName == "container" {
                let extDir = dir.appending(
                    path: "Library/Application Support/PRBPosterExtensionDataStore/\(extVer)/Extensions",
                    directoryHint: .isDirectory
                )
                var result: [String: [URL]] = [:]
                for ext in try FileManager.default.contentsOfDirectory(
                    at: extDir,
                    includingPropertiesForKeys: nil,
                    options: .skipsHiddenFiles
                ) {
                    let descrDir = ext.appending(path: "descriptors", directoryHint: .isDirectory)
                    result[ext.lastPathComponent] = [descrDir]
                }
                return result
            }

            if ["descriptor", "descriptors", "ordered-descriptor", "ordered-descriptors"].contains(fileName) {
                return ["com.apple.WallpaperKit.CollectionsPoster": [dir]]
            }

            if ["video-descriptor", "video-descriptors"].contains(fileName) {
                return ["com.apple.PhotosUIPrivate.PhotosPosterProvider": [dir]]
            }
        }

        return nil
    }

    static func randomizeWallpaperID(at url: URL) throws {
        let randomizedID = Int.random(in: 9999...99999)
        var files: [URL] = []

        if let enumerator = FileManager.default.enumerator(
            at: url,
            includingPropertiesForKeys: [.isRegularFileKey],
            options: [.skipsHiddenFiles, .skipsPackageDescendants]
        ) {
            for case let fileURL as URL in enumerator {
                let values = try fileURL.resourceValues(forKeys: [.isRegularFileKey])
                if values.isRegularFile == true {
                    files.append(fileURL)
                }
            }
        }

        for file in files {
            switch file.lastPathComponent {
            case "com.apple.posterkit.provider.descriptor.identifier":
                try String(randomizedID).data(using: .utf8)?.write(to: file)

            case "com.apple.posterkit.provider.contents.userInfo":
                setPlistValue(file: file.path(), key: "wallpaperRepresentingIdentifier", value: randomizedID)

            case "Wallpaper.plist":
                setPlistValue(file: file.path(), key: "identifier", value: randomizedID)

            default:
                continue
            }
        }
    }

    private static func setPlistValue(file: String, key: String, value: Any) {
        guard let plistData = FileManager.default.contents(atPath: file),
              var plist = try? PropertyListSerialization.propertyList(
                from: plistData,
                options: [],
                format: nil
              ) as? [String: Any] else {
            return
        }

        plist[key] = value

        guard let updatedData = try? PropertyListSerialization.data(
            fromPropertyList: plist,
            format: .xml,
            options: 0
        ) else {
            return
        }

        try? updatedData.write(to: URL(fileURLWithPath: file))
    }
}
