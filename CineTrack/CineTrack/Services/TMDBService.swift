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
