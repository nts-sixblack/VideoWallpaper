import SwiftUI

struct ContentView: View {
    @Bindable var viewModel: CompanionViewModel

    var body: some View {
        NavigationSplitView {
            DeviceSidebarView(viewModel: viewModel)
        } detail: {
            DeviceDetailView(viewModel: viewModel)
        }
        .frame(minWidth: 760, minHeight: 520)
        .onAppear {
            viewModel.startAutoRefresh()
            Task { await viewModel.refreshDevices() }
        }
        .onDisappear {
            viewModel.stopAutoRefresh()
        }
    }
}

private struct DeviceSidebarView: View {
    @Bindable var viewModel: CompanionViewModel

    var body: some View {
        List(viewModel.devices, selection: $viewModel.selectedDeviceID) { device in
            VStack(alignment: .leading, spacing: 4) {
                Text(device.name)
                    .font(.headline)
                Text(device.displaySubtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .tag(device.id)
        }
        .onChange(of: viewModel.selectedDeviceID) { _, newValue in
            guard newValue != nil else { return }
            Task { await viewModel.loadPosterBoardHash() }
        }
        .navigationTitle("Devices")
        .toolbar {
            ToolbarItem {
                if viewModel.isRefreshing {
                    ProgressView()
                        .controlSize(.small)
                } else {
                    Button("Refresh", systemImage: "arrow.clockwise") {
                        Task { await viewModel.refreshDevices() }
                    }
                }
            }
        }
        .overlay {
            if viewModel.devices.isEmpty && !viewModel.isRefreshing {
                ContentUnavailableView(
                    "No Devices",
                    systemImage: "cable.connector",
                    description: Text("Connect your iPhone or iPad via USB, unlock it, and tap Trust.")
                )
            }
        }
    }
}

private struct DeviceDetailView: View {
    @Bindable var viewModel: CompanionViewModel

    var body: some View {
        Group {
            if let device = viewModel.selectedDevice {
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        GroupBox {
                            VStack(alignment: .leading, spacing: 8) {
                                LabeledContent("Name", value: device.name)
                                LabeledContent("Model", value: device.productType)
                                LabeledContent("iOS", value: device.osVersion)
                                LabeledContent("Connection", value: device.connectionType)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }

                        GroupBox("PosterBoard App Hash") {
                            VStack(alignment: .leading, spacing: 12) {
                                if viewModel.isLoadingHash {
                                    ProgressView("Reading PosterBoard container...")
                                } else if let hash = viewModel.posterBoardHash {
                                    Text(hash)
                                        .font(.body.monospaced())
                                        .textSelection(.enabled)
                                        .frame(maxWidth: .infinity, alignment: .leading)

                                    HStack {
                                        Button("Send to VideoWallpaper", systemImage: "paperplane") {
                                            Task { await viewModel.sendHashToDevice() }
                                        }
                                        .disabled(viewModel.isSendingHash)

                                        Button("Copy Hash", systemImage: "doc.on.doc") {
                                            viewModel.copyHashToClipboard()
                                        }

                                        if viewModel.isSendingHash {
                                            ProgressView()
                                                .controlSize(.small)
                                        }
                                    }
                                } else {
                                    Text("Could not load PosterBoard hash for this device.")
                                        .foregroundStyle(.secondary)
                                    Button("Retry", systemImage: "arrow.clockwise") {
                                        Task { await viewModel.loadPosterBoardHash() }
                                    }
                                }
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }

                        GroupBox("How to use") {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("1. Connect and trust this Mac on your device.")
                                Text("2. Open VideoWallpaper on the device and go to Settings.")
                                Text("3. Tap Detect in the App Hash section.")
                                Text("4. Click Send to VideoWallpaper on this Mac.")
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }

                        if let status = viewModel.statusMessage {
                            Text(status)
                                .foregroundStyle(.secondary)
                        }

                        if let error = viewModel.errorMessage {
                            Text(error)
                                .foregroundStyle(.red)
                        }
                    }
                    .padding()
                }
            } else {
                ContentUnavailableView(
                    "Select a Device",
                    systemImage: "iphone",
                    description: Text("Choose a connected device to read and send the PosterBoard app hash.")
                )
            }
        }
        .navigationTitle(viewModel.selectedDevice?.name ?? "VideoWallpaper Companion")
    }
}

#Preview {
    ContentView(viewModel: CompanionViewModel())
}
