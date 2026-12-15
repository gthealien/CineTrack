import SwiftUI
import SwiftData

struct ContentView: View {

    var body: some View {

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
        .preferredColorScheme(.dark)
    }
}

#Preview {
    ContentView()
        .modelContainer(
            for: SavedMovie.self,
            inMemory: true
        )
}
