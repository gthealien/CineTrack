import SwiftUI
import SwiftData

struct ContentView: View {

    @State private var showSplash = true

    var body: some View {

        ZStack {

            TabView {

                DiscoverView()
                    .tabItem {
                        Label(
                            "Discover",
                            systemImage: "film"
                        )
                    }

                SearchView()
                    .tabItem {
                        Label(
                            "Search",
                            systemImage: "magnifyingglass"
                        )
                    }

                WatchlistView()
                    .tabItem {
                        Label(
                            "Watchlist",
                            systemImage: "bookmark"
                        )
                    }
            }
            .tint(CineTrackTheme.green)
            .accessibilityHidden(showSplash)
            .allowsHitTesting(!showSplash)

            if showSplash {

                SplashView()
                    .transition(.opacity)
                    .zIndex(1)
            }
        }
        .preferredColorScheme(.dark)
        .task {

            guard showSplash else { return }

            do {

                try await Task.sleep(for: .seconds(1.5))

            } catch {

                return
            }

            withAnimation(.easeInOut(duration: 0.4)) {

                showSplash = false
            }
        }
    }
}

#Preview {

    ContentView()
        .modelContainer(
            for: SavedMovie.self,
            inMemory: true
        )
}
