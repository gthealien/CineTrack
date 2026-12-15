import Foundation

struct MovieDetails: Codable {

    let id: Int
    let runtime: Int?
    let genres: [MovieGenre]
    let tagline: String?
    let status: String?
    let budget: Int?
    let revenue: Int?

    var formattedRuntime: String {

        guard let runtime, runtime > 0 else {
            return "Runtime TBA"
        }

        let hours = runtime / 60
        let minutes = runtime % 60

        if hours == 0 {
            return "\(minutes)m"
        }

        return "\(hours)h \(minutes)m"
    }
}

struct MovieGenre: Codable, Identifiable {

    let id: Int
    let name: String
}
