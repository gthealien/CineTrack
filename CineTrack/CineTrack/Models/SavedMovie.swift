import Foundation
import SwiftData

@Model
final class SavedMovie {

    @Attribute(.unique)
    var movieID: Int

    var title: String
    var overview: String
    var posterPath: String?
    var backdropPath: String?
    var releaseDate: String?
    var voteAverage: Double
    var voteCount: Int

    var dateAdded: Date
    var isWatched: Bool
    var personalRating: Int

    init(movie: Movie) {
        self.movieID = movie.id
        self.title = movie.title
        self.overview = movie.overview
        self.posterPath = movie.posterPath
        self.backdropPath = movie.backdropPath
        self.releaseDate = movie.releaseDate
        self.voteAverage = movie.voteAverage
        self.voteCount = movie.voteCount

        self.dateAdded = Date()
        self.isWatched = false
        self.personalRating = 0
    }

    var movie: Movie {
        Movie(
            id: movieID,
            title: title,
            overview: overview,
            posterPath: posterPath,
            backdropPath: backdropPath,
            releaseDate: releaseDate,
            voteAverage: voteAverage,
            voteCount: voteCount
        )
    }
}
