import SwiftUI

struct ExploreView: View {
    @Environment(AppState.self) private var appState

    @State private var wallpapers: [DownloadableWallpaper] = []
    @State private var wallpaperTypeSelection = 0
    @State private var filterType: WallpaperFilterType = .random
    @State private var searchTerm = ""
    @State private var isLoading = false
    @State private var loadError: String?
    @State private var pendingDownload: DownloadableWallpaper?
    @State private var showDownloadConfirmation = false

    private let gridColumns = [GridItem(.adaptive(minimum: 165))]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack {
                    Picker("Wallpaper Type", selection: $wallpaperTypeSelection) {
                        Text("Custom").tag(0)
                        Text("Apple").tag(1)
                    }
                    .pickerStyle(.segmented)
                }
                .padding(.horizontal)
                .padding(.bottom, 8)

                if isLoading && wallpapers.isEmpty {
                    ProgressView()
                        .controlSize(.large)
                        .padding(.top, 40)
                } else if let loadError {
                    ContentUnavailableView(
                        "Failed to Load",
                        systemImage: "wifi.exclamationmark",
                        description: Text(loadError)
                    )
                    .padding(.top, 24)
                } else {
                    LazyVGrid(columns: gridColumns, spacing: 8) {
                        ForEach(filteredWallpapers) { wallpaper in
                            Button {
                                pendingDownload = wallpaper
                                showDownloadConfirmation = true
                            } label: {
                                ExploreWallpaperCard(
                                    wallpaper: wallpaper,
                                    previewURL: appState.cowabungaAPI.previewURL(for: wallpaper)
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding()
                }
            }
            .searchable(text: $searchTerm)
            .navigationTitle("Explore")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Picker("Filter", selection: $filterType) {
                            ForEach(WallpaperFilterType.allCases, id: \.self) { type in
                                Text(type.rawValue).tag(type)
                            }
                        }
                    } label: {
                        Image(systemName: "line.3.horizontal.decrease.circle")
                    }
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Button("Refresh", systemImage: "arrow.clockwise") {
                        Task { await loadWallpapers() }
                    }
                }
            }
            .task {
                await loadWallpapers()
            }
            .onChange(of: wallpaperTypeSelection) { _, _ in
                Task { await loadWallpapers() }
            }
            .onChange(of: filterType) { _, _ in
                wallpapers = appState.cowabungaAPI.filterWallpapers(wallpapers, filter: filterType)
            }
            .confirmationDialog(
                "Download Tendies File",
                isPresented: $showDownloadConfirmation,
                presenting: pendingDownload
            ) { wallpaper in
                Button("Download \(wallpaper.name)") {
                    Task { await download(wallpaper) }
                }
                Button("Cancel", role: .cancel) {}
            } message: { wallpaper in
                Text("Would you like to download \(wallpaper.name)?")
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
        }
    }

    private var filteredWallpapers: [DownloadableWallpaper] {
        guard !searchTerm.isEmpty else { return wallpapers }

        return wallpapers.filter { wallpaper in
            wallpaper.name.localizedStandardContains(searchTerm)
                || (wallpaper.authors ?? "").localizedStandardContains(searchTerm)
        }
    }

    private var selectedWallpaperType: DownloadableWallpaper.WallpaperType {
        wallpaperTypeSelection == 1 ? .apple : .custom
    }

    private func loadWallpapers() async {
        isLoading = true
        loadError = nil
        defer { isLoading = false }

        do {
            await appState.cowabungaAPI.prepare()
            var fetched = try await appState.cowabungaAPI.fetchWallpapers(type: selectedWallpaperType)
            fetched = appState.cowabungaAPI.filterWallpapers(fetched, filter: filterType)
            wallpapers = fetched
        } catch {
            loadError = error.localizedDescription
        }
    }

    private func download(_ wallpaper: DownloadableWallpaper) async {
        guard let url = appState.cowabungaAPI.downloadURL(for: wallpaper) else {
            appState.presentAlert(
                title: String(localized: "Could not download wallpaper!"),
                message: String(localized: "Invalid download URL.")
            )
            return
        }

        isLoading = true
        await appState.downloadTendies(from: url)
        isLoading = false
    }
}

private struct ExploreWallpaperCard: View {
    let wallpaper: DownloadableWallpaper
    let previewURL: URL?

    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                Color.gray.opacity(0.25)
                if let previewURL {
                    WallpaperPreviewImage(url: previewURL, isGIF: wallpaper.previewIsGIF)
                }
            }
            .frame(minHeight: 120)
            .clipShape(.rect(cornerRadius: 12, style: .continuous))

            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(wallpaper.name)
                        .lineLimit(1)
                    if let authors = wallpaper.authors {
                        Text(authors)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                }
                Spacer()
                Image(systemName: "arrow.down.circle")
                    .foregroundStyle(.tint)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
        }
        .background(.secondary.opacity(0.12), in: .rect(cornerRadius: 12))
    }
}
