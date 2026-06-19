import Foundation

public enum CompanionConstants {
    public static let iosBundleID = "nts.sixblack.VideoWallpaper"
    public static let posterBoardBundleID = "com.apple.PosterBoard"
    public static let posterBoardHashFileName = "NuggetPosterBoardHash"
    public static let deepLinkScheme = "videowallpaper"
    public static let iosExecutableName = "VideoWallpaper"
    public static let liveContainerExecutableName = "LiveContainer"
}

public enum HashFileNaming {
    /// Nugget naming pattern: `Nugget` + bundle suffix + `Hash`
    /// e.g. `com.apple.PosterBoard` → `NuggetPosterBoardHash`
    public static func hashFileName(for bundleID: String) -> String {
        let suffix = bundleID.replacing("com.apple.", with: "")
        return "Nugget\(suffix)Hash"
    }
}

public enum ContainerPathParsing {
  private static let containerPrefix = "/private/var/mobile/Containers/Data/Application/"

    public static func containerUUID(from containerPath: String) -> String? {
        let trimmed = containerPath.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.hasPrefix(containerPrefix) else { return nil }
        let uuid = String(trimmed.dropFirst(containerPrefix.count))
        return uuid.isEmpty ? nil : uuid
    }
}
