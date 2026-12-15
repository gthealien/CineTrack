import SwiftUI

struct MovieCard: View {

    let movie: Movie

    var width: CGFloat = 135

    var showReleaseDate: Bool = false

    var body: some View {

        VStack(alignment: .leading, spacing: 8) {

            CachedAsyncImage(
                url: movie.posterURL
            )
            .frame(
                width: width,
                height: width * 1.5
            )
            .clipped()
            .clipShape(
                RoundedRectangle(cornerRadius: 12)
            )
            .overlay(alignment: .topTrailing) {

                HStack(spacing: 4) {

                    Image(systemName: "star.fill")
                        .font(.caption2)

                    Text(movie.formattedRating)
                        .font(.caption)
                        .fontWeight(.bold)
                }
                .foregroundStyle(
                    CineTrackTheme.green
                )
                .padding(7)
                .background(
                    Color.black.opacity(0.8)
                )
                .clipShape(Capsule())
                .padding(6)
            }

            Text(movie.title)
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundStyle(
                    CineTrackTheme.textPrimary
                )
                .lineLimit(2)

            Text(
                showReleaseDate
                    ? movie.formattedReleaseDate
                    : movie.releaseYear
            )
            .font(.caption)
            .foregroundStyle(
                CineTrackTheme.textSecondary
            )
        }
        .frame(
            width: width,
            alignment: .leading
        )
    }
}
