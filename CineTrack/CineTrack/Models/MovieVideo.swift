import Foundation

struct MovieVideoResponse: Codable {

    let id: Int
    let results: [MovieVideo]
}

struct MovieVideo: Codable, Identifiable {

    let id: String
    let key: String
    let name: String
    let site: String
    let type: String
    let official: Bool

    var youtubeURL: URL? {

        guard site == "YouTube" else {
            return nil
        }

        return URL(
            string: "https://www.youtube.com/watch?v=\(key)"
        )
    }
}
