import SwiftUI

struct OnboardingPage: Identifiable {
    let id = UUID()
    let title: String
    let description: String
    let systemImage: String
    let link: URL?
    let linkTitle: String?

    init(
        title: String,
        description: String,
        systemImage: String,
        link: URL? = nil,
        linkTitle: String? = nil
    ) {
        self.title = title
        self.description = description
        self.systemImage = systemImage
        self.link = link
        self.linkTitle = linkTitle
    }
}

let onboardingPages: [OnboardingPage] = [
    OnboardingPage(
        title: "Welcome to VideoWallpaper",
        description: "Install custom PosterBoard lock screen wallpapers from .tendies files.",
        systemImage: "photo.on.rectangle.angled"
    ),
    OnboardingPage(
        title: "Use the Mac Companion",
        description: "Run VideoWallpaper Companion on your Mac to obtain your PosterBoard app container hash.",
        systemImage: "desktopcomputer",
        link: nil,
        linkTitle: nil
    ),
    OnboardingPage(
        title: "Set Your App Hash",
        description: "Enter or detect your PosterBoard hash in Settings before applying wallpapers.",
        systemImage: "lock.app.dashed"
    ),
    OnboardingPage(
        title: "Find Wallpapers",
        description: "Browse the Explore tab or visit cowabun.ga to download .tendies files.",
        systemImage: "safari",
        link: URL(string: PosterBoardService.wallpapersURL),
        linkTitle: "Find Wallpapers"
    ),
]

let resetCollectionsPages: [OnboardingPage] = [
    OnboardingPage(
        title: "How to Reset Collections",
        description: "Due to the way this exploit works, it cannot delete files.\n\nHere is a guide on how to do it manually.",
        systemImage: "arrow.clockwise.circle"
    ),
    OnboardingPage(
        title: "Open the Language Settings",
        description: "Inside the Settings app, navigate to General > Language & Region",
        systemImage: "globe"
    ),
    OnboardingPage(
        title: "Set the Primary Language",
        description: "It doesn't matter what you set it to.\n\nAfterwards set it back to your native language.",
        systemImage: "character.book.closed"
    ),
    OnboardingPage(
        title: "Verify That It Worked",
        description: "Everything on PosterBoard should refresh. Check the Collections to see if they reset.",
        systemImage: "checkmark.circle"
    ),
]

struct OnboardingView: View {
    let pages: [OnboardingPage]
    let finishButtonTitle: String
    @Binding var isFinished: Bool
    @State private var currentPage = 0

    init(
        pages: [OnboardingPage] = onboardingPages,
        finishButtonTitle: String = "Get Started",
        isFinished: Binding<Bool>
    ) {
        self.pages = pages
        self.finishButtonTitle = finishButtonTitle
        self._isFinished = isFinished
    }

    var body: some View {
        VStack(spacing: 24) {
            TabView(selection: $currentPage) {
                ForEach(Array(pages.enumerated()), id: \.element.id) { index, page in
                    VStack(spacing: 20) {
                        Image(systemName: page.systemImage)
                            .font(.system(size: 72))
                            .foregroundStyle(.tint)
                            .padding(.top, 40)

                        Text(page.title)
                            .font(.title.bold())
                            .multilineTextAlignment(.center)

                        Text(page.description)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)

                        if let link = page.link, let linkTitle = page.linkTitle {
                            Link(linkTitle, destination: link)
                                .padding(.top, 8)
                        }

                        Spacer()
                    }
                    .tag(index)
                    .padding()
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .always))

            Button(currentPage == pages.count - 1 ? finishButtonTitle : "Continue") {
                if currentPage < pages.count - 1 {
                    currentPage += 1
                } else {
                    isFinished = true
                }
            }
            .buttonStyle(.borderedProminent)
            .padding(.horizontal)
            .padding(.bottom)
        }
    }
}
