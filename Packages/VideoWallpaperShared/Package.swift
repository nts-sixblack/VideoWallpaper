// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "VideoWallpaperShared",
    platforms: [
        .iOS(.v17),
        .macOS(.v14),
    ],
    products: [
        .library(name: "VideoWallpaperShared", targets: ["VideoWallpaperShared"]),
    ],
    targets: [
        .target(name: "VideoWallpaperShared"),
        .testTarget(
            name: "VideoWallpaperSharedTests",
            dependencies: ["VideoWallpaperShared"]
        ),
    ]
)
