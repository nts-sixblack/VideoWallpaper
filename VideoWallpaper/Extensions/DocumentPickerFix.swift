import UIKit
import UniformTypeIdentifiers

extension UIDocumentPickerViewController {
    @objc
    func videowallpaper_init(
        forOpeningContentTypes contentTypes: [UTType],
        asCopy: Bool
    ) -> UIDocumentPickerViewController {
        videowallpaper_init(forOpeningContentTypes: contentTypes, asCopy: true)
    }
}

enum DocumentPickerFix {
    static func install() {
        guard
            let originalMethod = class_getInstanceMethod(
                UIDocumentPickerViewController.self,
                #selector(UIDocumentPickerViewController.init(forOpeningContentTypes:asCopy:))
            ),
            let swizzledMethod = class_getInstanceMethod(
                UIDocumentPickerViewController.self,
                #selector(UIDocumentPickerViewController.videowallpaper_init(forOpeningContentTypes:asCopy:))
            )
        else {
            return
        }

        method_exchangeImplementations(originalMethod, swizzledMethod)
    }
}
