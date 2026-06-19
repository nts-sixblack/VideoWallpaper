import SwiftUI

struct SettingsView: View {
    @Environment(AppState.self) private var appState
    @AppStorage("pbHash") private var pbHash = ""
    @AppStorage("finishedTutorial") private var finishedTutorial = true

    @State private var checkingForHash = false
    @State private var hashCheckTask: Task<Void, Never>?
    @State private var showWaitingForHash = false
    @State private var cacheAlertMessage: String?
    @State private var showResetConfirmation = false
    @State private var resetAlertTitle: String?
    @State private var resetAlertMessage: String?
    @State private var hideResetTutorial = true

    var body: some View {
        NavigationStack {
            List {
                Section {
                    TextField("Enter PosterBoard App Hash", text: $pbHash)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .font(.body.monospaced())

                    HStack {
                        Spacer()
                        if checkingForHash {
                            ProgressView()
                        }
                        Button("Detect") {
                            startWaitingForHash()
                        }
                        .disabled(checkingForHash)
                    }
                } header: {
                    Label("App Hash", systemImage: "lock.app.dashed")
                } footer: {
                    Text("Connect your device to VideoWallpaper Companion on your Mac and tap Detect, then send the hash from the Mac app.")
                }

                Section {
                    Button("Replay Tutorial", systemImage: "questionmark.circle") {
                        finishedTutorial = false
                    }

                    Button("Reset Collections", systemImage: "arrow.clockwise.circle", role: .destructive) {
                        handleResetCollectionsTap()
                    }
                    .disabled(pbHash.isEmpty)

                    Button("Clear App Cache", systemImage: "trash.circle", role: .destructive) {
                        clearCache()
                    }
                } header: {
                    Label("Actions", systemImage: "gear")
                }

                Section {
                    if let shortcutURL = URL(string: PosterBoardService.shortcutURL) {
                        Link(destination: shortcutURL) {
                            Label("Download Fallback Shortcut", systemImage: "arrow.down.circle")
                        }
                    }
                    if let nuggetURL = URL(string: "https://github.com/leminlimez/Nugget/releases/latest") {
                        Link(destination: nuggetURL) {
                            Label("Nugget GitHub", systemImage: "link")
                        }
                    }
                    if let wallpapersURL = URL(string: PosterBoardService.wallpapersURL) {
                        Link(destination: wallpapersURL) {
                            Label("Browse Wallpapers Online", systemImage: "safari")
                        }
                    }
                } header: {
                    Label("Links", systemImage: "link")
                }
            }
            .navigationTitle("Settings")
            .alert("Waiting for app hash...", isPresented: $showWaitingForHash) {
                Button("Cancel", role: .cancel) {
                    cancelWaitingForHash()
                }
            } message: {
                Text("Connect your device to VideoWallpaper Companion on your Mac, tap Detect here, then send the hash from the Mac app.")
            }
            .alert("Cache Cleared", isPresented: Binding(
                get: { cacheAlertMessage != nil },
                set: { if !$0 { cacheAlertMessage = nil } }
            )) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(cacheAlertMessage ?? "")
            }
            .confirmationDialog(
                String(localized: "Reset Collections"),
                isPresented: $showResetConfirmation,
                titleVisibility: .visible
            ) {
                Button(String(localized: "Reset Collections"), role: .destructive) {
                    performResetCollections()
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text(String(localized: "Do you want to reset collections?"))
            }
            .alert(resetAlertTitle ?? "", isPresented: Binding(
                get: { resetAlertMessage != nil },
                set: { if !$0 { resetAlertMessage = nil; resetAlertTitle = nil } }
            )) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(resetAlertMessage ?? "")
            }
            .overlay {
                if !hideResetTutorial {
                    OnboardingView(
                        pages: resetCollectionsPages,
                        finishButtonTitle: "Done",
                        isFinished: $hideResetTutorial
                    )
                    .background(.regularMaterial)
                    .transition(.opacity)
                }
            }
            .animation(.easeOut(duration: 0.5), value: hideResetTutorial)
        }
    }

    private func handleResetCollectionsTap() {
        if #available(iOS 18.0, *), PosterBoardService.currentSystemLanguage() != nil {
            showResetConfirmation = true
        } else {
            hideResetTutorial = false
        }
    }

    private func performResetCollections() {
        switch appState.resetCollections() {
        case .success:
            resetAlertTitle = String(localized: "Collections Successfully Reset!")
            resetAlertMessage = String(localized: "Your PosterBoard will refresh automatically.")
        case .failure(let error):
            resetAlertTitle = String(localized: "Reset Failed")
            resetAlertMessage = error.localizedDescription
        }
    }

    private func startWaitingForHash() {
        let hashPath = SymLinkService.posterBoardHashURL()
        if !FileManager.default.fileExists(atPath: hashPath.path()) {
            showWaitingForHash = true
        }

        checkingForHash = true
        hashCheckTask = Task {
            while !FileManager.default.fileExists(atPath: hashPath.path()) {
                try? await Task.sleep(for: .milliseconds(500))
                if Task.isCancelled { return }
            }

            do {
                let contents = try String(contentsOf: hashPath, encoding: .utf8)
                    .trimmingCharacters(in: .whitespacesAndNewlines)
                try? FileManager.default.removeItem(at: hashPath)
                pbHash = contents
            } catch {
                cacheAlertMessage = error.localizedDescription
            }

            checkingForHash = false
            showWaitingForHash = false
            hashCheckTask = nil
        }
    }

    private func cancelWaitingForHash() {
        hashCheckTask?.cancel()
        hashCheckTask = nil
        checkingForHash = false
        showWaitingForHash = false
    }

    private func clearCache() {
        do {
            try PosterBoardService.clearCache()
            cacheAlertMessage = String(localized: "App cache successfully cleared.")
        } catch {
            cacheAlertMessage = error.localizedDescription
        }
    }
}
