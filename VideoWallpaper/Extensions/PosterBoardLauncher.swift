import Foundation
import UIKit

enum PosterBoardLauncher {
    static func openPosterBoard() -> Bool {
        guard let workspaceClass = objc_getClass("LSApplicationWorkspace") as? NSObject.Type else {
            return false
        }

        guard
            let workspace = workspaceClass.perform(NSSelectorFromString("defaultWorkspace"))?
                .takeUnretainedValue() as? NSObject
        else {
            return false
        }

        let opened = workspace.perform(
            NSSelectorFromString("openApplicationWithBundleID:"),
            with: "com.apple.PosterBoard"
        )
        return opened != nil
    }

    static func openPosterBoardShortcut() {
        guard let url = URL(string: "shortcuts://run-shortcut?name=PosterBoard") else { return }
        UIApplication.shared.open(url)
    }
}
