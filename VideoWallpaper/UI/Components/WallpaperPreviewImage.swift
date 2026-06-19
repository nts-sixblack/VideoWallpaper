import ImageIO
import SwiftUI
import UIKit

struct WallpaperPreviewImage: View {
    let url: URL
    let isGIF: Bool

    var body: some View {
        Group {
            if isGIF, let image = Self.firstFrame(from: url) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
            } else {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .empty:
                        Color.gray.opacity(0.3)
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFit()
                    case .failure:
                        Color.gray.opacity(0.3)
                            .overlay {
                                Image(systemName: "photo")
                                    .foregroundStyle(.secondary)
                            }
                    @unknown default:
                        Color.gray.opacity(0.3)
                    }
                }
            }
        }
    }

    private static func firstFrame(from url: URL) -> UIImage? {
        guard
            let data = try? Data(contentsOf: url),
            let source = CGImageSourceCreateWithData(data as CFData, nil),
            let cgImage = CGImageSourceCreateImageAtIndex(source, 0, nil)
        else {
            return nil
        }
        return UIImage(cgImage: cgImage)
    }
}
