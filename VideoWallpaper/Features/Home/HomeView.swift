import SwiftUI

struct HomeView: View {
    @Environment(AppState.self) private var appState
    @AppStorage("pbHash") private var pbHash = ""

    @State private var showTendiesImporter = false

    var body: some View {
        @Bindable var appState = appState

        NavigationStack {
            List {
                Section {
                    Button("Select Tendies", systemImage: "document.circle") {
                        showTendiesImporter = true
                    }
                }

                if !appState.selectedTendies.isEmpty {
                    Section {
                        ForEach(appState.selectedTendies, id: \.self) { tendie in
                            Text(tendie.deletingPathExtension().lastPathComponent)
                        }
                        .onDelete { offsets in
                            appState.removeTendies(at: offsets)
                        }
                    } header: {
                        Label("Selected Tendies", systemImage: "document")
                    }
                }

                Section {
                    if pbHash.isEmpty {
                        Text("Enter your PosterBoard app hash in Settings.")
                            .foregroundStyle(.secondary)
                    } else if appState.selectedTendies.isEmpty {
                        Text("Select one or more .tendies files to apply.")
                            .foregroundStyle(.secondary)
                    } else {
                        Button("Apply Wallpapers", systemImage: "paintbrush.pointed") {
                            appState.applyWallpapers(appHash: pbHash)
                        }
                        .disabled(!appState.canApply)
                    }
                } header: {
                    Label("Apply", systemImage: "lock.screen")
                }
            }
            .navigationTitle("Home")
            .fileImporter(
                isPresented: $showTendiesImporter,
                allowedContentTypes: [AppState.tendiesContentType],
                allowsMultipleSelection: true
            ) { result in
                switch result {
                case .success(let urls):
                    appState.importTendies(from: urls)
                case .failure(let error):
                    appState.presentAlert(
                        title: String(localized: "Import Failed"),
                        message: error.localizedDescription
                    )
                }
            }
            .overlay {
                if appState.isApplying {
                    LoadingOverlay(message: appState.applyStatusMessage)
                }
            }
            .alert(
                appState.alertTitle ?? "",
                isPresented: Binding(
                    get: { appState.showAlert },
                    set: { appState.showAlert = $0 }
                )
            ) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(appState.alertMessage ?? "")
            }
            .alert("Success!", isPresented: $appState.showApplySuccess) {
                Button("OK") {
                    openPosterBoardAfterApply()
                }
            } message: {
                Text("The PosterBoard app will now open. Please close it from the app switcher.")
            }
        }
    }

    private func openPosterBoardAfterApply() {
        if !PosterBoardLauncher.openPosterBoard() {
            PosterBoardLauncher.openPosterBoardShortcut()
        }
    }
}
