import Foundation

struct Genre: Identifiable, Hashable {

    let id: Int
    let name: String
    let icon: String

    static let allGenres: [Genre] = [

        Genre(id: 0, name: "All", icon: "film"),

        Genre(id: 28, name: "Action", icon: "bolt.fill"),

        Genre(id: 12, name: "Adventure", icon: "map.fill"),

        Genre(id: 16, name: "Animation", icon: "paintbrush.fill"),

        Genre(id: 35, name: "Comedy", icon: "face.smiling"),

        Genre(id: 80, name: "Crime", icon: "magnifyingglass"),

        Genre(id: 18, name: "Drama", icon: "theatermasks.fill"),

        Genre(id: 10751, name: "Family", icon: "person.3.fill"),

        Genre(id: 14, name: "Fantasy", icon: "sparkles"),

        Genre(id: 27, name: "Horror", icon: "moon.stars.fill"),

        Genre(id: 9648, name: "Mystery", icon: "questionmark.circle"),

        Genre(id: 10749, name: "Romance", icon: "heart.fill"),

        Genre(id: 878, name: "Sci-Fi", icon: "star.circle.fill"),

        Genre(id: 53, name: "Thriller", icon: "eye.fill")

    ]
}
