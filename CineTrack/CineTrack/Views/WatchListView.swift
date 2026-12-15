import SwiftUI

struct WatchlistView: View {
    @State private var selectedTab = "To Watch"
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Picker("Watchlist", selection: $selectedTab) {
                    Text("To Watch").tag("To Watch")
                    Text("Watched").tag("Watched")
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)
                
                if selectedTab == "To Watch" {
                    ContentUnavailableView(
                        "Your Watchlist Is Empty",
                        systemImage: "bookmark",
                        description: Text(
                            "Save movies you want to watch later."
                        )
                    )
                } else {
                    ContentUnavailableView(
                        "No Watched Movies",
                        systemImage: "checkmark.circle",
                        description: Text(
                            "Movies you have watched will appear here."
                        )
                    )
                }
                
                Spacer()
            }
            .padding(.top)
            .navigationTitle("My Watchlist")
        }
    }
}

#Preview {
    WatchlistView()
        .preferredColorScheme(.dark)
}
