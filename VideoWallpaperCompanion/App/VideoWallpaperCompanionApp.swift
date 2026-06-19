import SwiftUI

@main
struct VideoWallpaperCompanionApp: App {
    @State private var viewModel = CompanionViewModel()

    var body: some Scene {
        WindowGroup {
            ContentView(viewModel: viewModel)
        }
        .windowResizability(.contentSize)
    }
}
