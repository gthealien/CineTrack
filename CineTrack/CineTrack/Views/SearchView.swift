import SwiftUI

struct SearchView: View {
    @State private var searchText = ""
    
    var body: some View {
        NavigationStack {
            VStack {
                if searchText.isEmpty {
                    ContentUnavailableView(
                        "Find a Movie",
                        systemImage: "magnifyingglass",
                        description: Text(
                            "Search for your favorite movies."
                        )
                    )
                } else {
                    ContentUnavailableView(
                        "Search Movies",
                        systemImage: "film",
                        description: Text(
                            "Results for \(searchText) will appear here."
                        )
                    )
                }
            }
            .navigationTitle("Search")
            .searchable(
                text: $searchText,
                prompt: "Search movies"
            )
        }
    }
}

#Preview {
    SearchView()
        .preferredColorScheme(.dark)
}
