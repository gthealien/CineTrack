import Foundation
import Combine

@MainActor
final class MovieDetailViewModel: ObservableObject {

    @Published var details: MovieDetails?
    @Published var trailer: MovieVideo?
    @Published var recommendations: [Movie] = []

    @Published var isLoading = true
    @Published var errorMessage: String?

    func loadMovieDetails(movieID: Int) async {

        isLoading = true
        errorMessage = nil

        defer {
            isLoading = false
        }

        async let detailsRequest = try? TMDBService.shared
            .fetchMovieDetails(movieID: movieID)

        async let videosRequest = try? TMDBService.shared
            .fetchMovieVideos(movieID: movieID)

        async let recommendationsRequest = try? TMDBService.shared
            .fetchRecommendations(movieID: movieID)

        let results = await (
            detailsRequest,
            videosRequest,
            recommendationsRequest
        )

        guard !Task.isCancelled else {
            return
        }

        details = results.0

        let videos = results.1 ?? []

        let trailers = videos.filter {
            $0.site == "YouTube" &&
            $0.type == "Trailer"
        }

        trailer = trailers.first {
            $0.official
        } ?? trailers.first

        recommendations = results.2 ?? []

        if details == nil {
            errorMessage = "Additional movie details are unavailable."
        }
    }
}
