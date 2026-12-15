import Foundation
import Combine

@MainActor
final class SearchViewModel: ObservableObject {

    @Published var searchText = ""
    @Published var movies: [Movie] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var hasSearched = false

    func searchMovies(query: String) async {

        let query = query.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard !Task.isCancelled else {
            return
        }

        errorMessage = nil
        movies = []
        hasSearched = false

        guard !query.isEmpty else {
            isLoading = false
            return
        }

        isLoading = true

        defer {
            if !Task.isCancelled {
                isLoading = false
            }
        }

        do {

            // Wait briefly before sending an API request.
            try await Task.sleep(nanoseconds: 400_000_000)

            let results = try await TMDBService.shared
                .searchMovies(query: query)

            try Task.checkCancellation()

            movies = results
            hasSearched = true

        } catch {

            guard !Task.isCancelled else {
                return
            }

            errorMessage = error.localizedDescription
            hasSearched = true
        }
    }

    func clearSearch() {

        searchText = ""
        movies = []
        errorMessage = nil
        hasSearched = false
        isLoading = false
    }
}
