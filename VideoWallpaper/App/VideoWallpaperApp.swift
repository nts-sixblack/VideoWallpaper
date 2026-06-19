import SwiftUI

@main
struct VideoWallpaperApp: App {
    @AppStorage("finishedTutorial") private var finishedTutorial = false
    @AppStorage("pbHash") private var pbHash = ""

    @State private var appState = AppState()

    init() {
        DocumentPickerFix.install()
    }

    var body: some Scene {
        WindowGroup {
            Group {
                if finishedTutorial {
                    RootView()
                } else {
                    OnboardingView(isFinished: $finishedTutorial)
                }
            }
            .environment(appState)
            .animation(.easeOut(duration: 0.4), value: finishedTutorial)
            .onOpenURL { url in
                handleOpenURL(url)
            }
        }
    }

    private func handleOpenURL(_ url: URL) {
        if url.absoluteString.hasPrefix("videowallpaper://app-hash") {
            if let components = URLComponents(url: url, resolvingAgainstBaseURL: false),
               let uuid = components.queryItems?.first(where: { $0.name == "uuid" })?.value {
                pbHash = uuid
            } else if url.absoluteString.contains("uuid=") {
                pbHash = url.absoluteString.replacing("videowallpaper://app-hash?uuid=", with: "")
            }
            return
        }

        if url.pathExtension.lowercased() == "tendies" {
            appState.importTendies(from: url)
            return
        }

        Task {
            await appState.handleDeepLink(url)
        }
    }
}
