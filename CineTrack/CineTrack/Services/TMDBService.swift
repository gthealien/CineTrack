import Foundation

enum TMDBError: LocalizedError {
    case missingToken
    case invalidURL
    case invalidResponse
    case requestFailed(Int)

    var errorDescription: String? {
        switch self {
        case .missingToken:
            return "The TMDB API token is missing."

        case .invalidURL:
            return "The request URL is invalid."

        case .invalidResponse:
            return "The server returned an invalid response."

        case .requestFailed(let statusCode):
            return "Request failed with status \(statusCode)."
        }
    }
}

struct TMDBService {
    static let shared = TMDBService()

    private let baseURL = "https://api.themoviedb.org/3"

    private var accessToken: String? {
        Bundle.main.object(
            forInfoDictionaryKey: "TMDBReadAccessToken"
        ) as? String
    }

    // MARK: - Trending Movies

    func fetchTrendingMovies() async throws -> [Movie] {
        let response: MovieResponse = try await request(
            endpoint: "/trending/movie/week"
        )

        return response.results
    }

    // MARK: - Popular Movies

    func fetchPopularMovies() async throws -> [Movie] {
        let response: MovieResponse = try await request(
            endpoint: "/movie/popular"
        )

        return response.results
    }

    // MARK: - Search Movies

    func searchMovies(query: String) async throws -> [Movie] {
        let response: MovieResponse = try await request(
            endpoint: "/search/movie",
            queryItems: [
                URLQueryItem(name: "query", value: query),
                URLQueryItem(name: "include_adult", value: "false")
            ]
        )

        return response.results
    }
    
    // MARK: - Now Playing Movies

    func fetchNowPlayingMovies() async throws -> [Movie] {

        let response: MovieResponse = try await request(
            endpoint: "/movie/now_playing"
        )

        return response.results
    }

    // MARK: - Upcoming Movies

    func fetchUpcomingMovies() async throws -> [Movie] {

        let response: MovieResponse = try await request(
            endpoint: "/movie/upcoming",
            queryItems: [
                URLQueryItem(name: "region", value: "US")
            ]
        )

        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        dateFormatter.locale = Locale(identifier: "en_US_POSIX")
        dateFormatter.timeZone = .current

        let today = Calendar.current.startOfDay(for: Date())

        return response.results.filter { movie in

            guard let releaseDate = movie.releaseDate,
                  let date = dateFormatter.date(from: releaseDate)
            else {
                return false
            }

            return date > today

        }.sorted {

            ($0.releaseDate ?? "") < ($1.releaseDate ?? "")
        }
    }

    // MARK: - Top Rated Movies

    func fetchTopRatedMovies() async throws -> [Movie] {

        let response: MovieResponse = try await request(
            endpoint: "/movie/top_rated"
        )

        return response.results
    }

    // MARK: - Movies by Genre

    func fetchMoviesByGenre(
        genreID: Int
    ) async throws -> [Movie] {

        let response: MovieResponse = try await request(
            endpoint: "/discover/movie",
            queryItems: [
                URLQueryItem(
                    name: "with_genres",
                    value: String(genreID)
                ),
                URLQueryItem(
                    name: "sort_by",
                    value: "popularity.desc"
                ),
                URLQueryItem(
                    name: "include_adult",
                    value: "false"
                )
            ]
        )

        return response.results
    }

    // MARK: - Movie Recommendations

    func fetchRecommendations(
        movieID: Int
    ) async throws -> [Movie] {

        let response: MovieResponse = try await request(
            endpoint: "/movie/\(movieID)/recommendations"
        )

        return response.results
    }

    // MARK: - Movie Details

    func fetchMovieDetails(
        movieID: Int
    ) async throws -> MovieDetails {

        let response: MovieDetails = try await request(
            endpoint: "/movie/\(movieID)"
        )

        return response
    }

    // MARK: - Movie Videos

    func fetchMovieVideos(
        movieID: Int
    ) async throws -> [MovieVideo] {

        let response: MovieVideoResponse = try await request(
            endpoint: "/movie/\(movieID)/videos"
        )

        return response.results
    }
    
    // MARK: - API Request

    private func request<T: Decodable>(
        endpoint: String,
        queryItems: [URLQueryItem] = []
    ) async throws -> T {

        guard let accessToken,
              !accessToken.isEmpty,
              !accessToken.hasPrefix("$(") else {
            throw TMDBError.missingToken
        }

        guard var components = URLComponents(
            string: baseURL + endpoint
        ) else {
            throw TMDBError.invalidURL
        }

        components.queryItems = [
            URLQueryItem(name: "language", value: "en-US")
        ] + queryItems

        guard let url = components.url else {
            throw TMDBError.invalidURL
        }

        var request = URLRequest(url: url)

        request.httpMethod = "GET"

        request.setValue(
            "Bearer \(accessToken)",
            forHTTPHeaderField: "Authorization"
        )

        request.setValue(
            "application/json",
            forHTTPHeaderField: "Accept"
        )

        let (data, response) = try await URLSession.shared.data(
            for: request
        )

        guard let httpResponse = response as? HTTPURLResponse else {
            throw TMDBError.invalidResponse
        }

        guard (200...299).contains(httpResponse.statusCode) else {
            throw TMDBError.requestFailed(httpResponse.statusCode)
        }

        return try JSONDecoder().decode(T.self, from: data)
    }
}
