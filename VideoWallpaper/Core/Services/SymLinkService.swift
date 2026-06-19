import Foundation
import VideoWallpaperShared

enum SymLinkService {
    static let posterBoardHashFileName = CompanionConstants.posterBoardHashFileName

    static func documentsDirectory() -> URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }

    static func lcDocumentsDirectory() -> URL {
        if let lcPath = ProcessInfo.processInfo.environment["LC_HOME_PATH"] {
            return URL(fileURLWithPath: "\(lcPath)/Documents")
        }
        return documentsDirectory()
    }

    static func posterBoardHashURL() -> URL {
        lcDocumentsDirectory().appending(path: posterBoardHashFileName)
    }

    private static func symlinkURL() -> URL {
        lcDocumentsDirectory().appending(path: ".Trash")
    }

    static func extensionVersion() -> String {
        if #available(iOS 17.0, *) {
            "61"
        } else {
            "59"
        }
    }

    static func createSymlink(to path: String) throws -> URL {
        let symURL = symlinkURL()
        cleanup()

        try FileManager.default.createSymbolicLink(
            at: symURL,
            withDestinationURL: URL(fileURLWithPath: path, isDirectory: true)
        )

        return symURL
    }

    static func createAppSymlink(for appHash: String) throws -> URL {
        try createSymlink(to: "/var/mobile/Containers/Data/Application/\(appHash)")
    }

    static func createDescriptorsSymlink(appHash: String, extensionID: String) throws -> URL {
        let extVer = extensionVersion()
        let path = "\(appHash)/Library/Application Support/PRBPosterExtensionDataStore/\(extVer)/Extensions/\(extensionID)/descriptors"
        return try createAppSymlink(for: path)
    }

    static func cleanup() {
        try? FileManager.default.removeItem(at: symlinkURL())
    }
}
