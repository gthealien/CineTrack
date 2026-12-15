import Foundation
import Combine

@MainActor
final class DiscoverViewModel: ObservableObject {

    @Published var trendingMovies: [Movie] = []
    @Published var popularMovies: [Movie] = []
    @Published var nowPlayingMovies: [Movie] = []
    @Published var upcomingMovies: [Movie] = []
    @Published var topRatedMovies: [Movie] = []

    @Published var genreMovies: [Movie] = []

    @Published var selectedGenre = Genre.allGenres[0]

    @Published var isLoading = true
    @Published var isGenreLoading = false

    @Published var errorMessage: String?
    @Published var genreError: String?

    // MARK: - Discover Movies

    func loadMovies() async {

        isLoading = true
        errorMessage = nil

        defer {
            isLoading = false
        }

        do {

            async let trending = TMDBService.shared
                .fetchTrendingMovies()

            async let popular = TMDBService.shared
                .fetchPopularMovies()

            async let nowPlaying = TMDBService.shared
                .fetchNowPlayingMovies()

            async let upcoming = TMDBService.shared
                .fetchUpcomingMovies()

            async let topRated = TMDBService.shared
                .fetchTopRatedMovies()

            let results = try await (
                trending,
                popular,
                nowPlaying,
                upcoming,
                topRated
            )

            try Task.checkCancellation()

            trendingMovies = results.0
            popularMovies = results.1
            nowPlayingMovies = results.2
            upcomingMovies = results.3
            topRatedMovies = results.4

        } catch {

            guard !Task.isCancelled else {
                return
            }

            errorMessage = error.localizedDescription
        }
    }

    // MARK: - Genre Filtering

    func loadGenreMovies(genre: Genre) async {

        guard !Task.isCancelled else {
            return
        }

        genreMovies = []
        genreError = nil

        guard genre.id != 0 else {

            isGenreLoading = false
            return
        }

        isGenreLoading = true

        defer {

            if !Task.isCancelled {
                isGenreLoading = false
            }
        }

        do {

            let movies = try await TMDBService.shared
                .fetchMoviesByGenre(genreID: genre.id)

            try Task.checkCancellation()

            genreMovies = movies

        } catch {

            guard !Task.isCancelled else {
                return
            }

            genreError = error.localizedDescription
        }
    }
}
