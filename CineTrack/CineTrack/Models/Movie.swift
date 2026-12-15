import Foundation

struct Movie: Codable, Identifiable, Hashable {
    let id: Int
    let title: String
    let overview: String
    let posterPath: String?
    let backdropPath: String?
    let releaseDate: String?
    let voteAverage: Double
    let voteCount: Int

    enum CodingKeys: String, CodingKey {
        case id
        case title
        case overview
        case posterPath = "poster_path"
        case backdropPath = "backdrop_path"
        case releaseDate = "release_date"
        case voteAverage = "vote_average"
        case voteCount = "vote_count"
    }

    var posterURL: URL? {
        guard let posterPath else {
            return nil
        }

        return URL(
            string: "https://image.tmdb.org/t/p/w500\(posterPath)"
        )
    }

    var backdropURL: URL? {
        guard let backdropPath else {
            return nil
        }

        return URL(
            string: "https://image.tmdb.org/t/p/w780\(backdropPath)"
        )
    }

    var releaseYear: String {
        guard let releaseDate,
              releaseDate.count >= 4 else {
            return "Unknown"
        }

        return String(releaseDate.prefix(4))
    }
    
    var formattedReleaseDate: String {

        guard let releaseDate else {
            return "Release date TBA"
        }

        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd"

        guard let date = formatter.date(from: releaseDate) else {
            return "Release date TBA"
        }

        formatter.dateFormat = "MMM d, yyyy"

        return formatter.string(from: date)
    }

    var formattedRating: String {
        String(format: "%.1f", voteAverage)
    }
}
