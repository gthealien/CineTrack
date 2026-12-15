import SwiftUI
import SwiftData

struct MovieDetailView: View {

    let movie: Movie

    @Environment(\.modelContext)
    private var modelContext

    @Query private var savedMovies: [SavedMovie]

    @State private var showError = false
    @State private var errorMessage = ""

    private var savedMovie: SavedMovie? {
        savedMovies.first {
            $0.movieID == movie.id
        }
    }

    private var isSaved: Bool {
        savedMovie != nil
    }
    
    var body: some View {
        GeometryReader { geometry in

            ScrollView {
                VStack(alignment: .leading, spacing: 24) {

                    backdropImage(
                        width: max(0, geometry.size.width - 40)
                    )

                    movieInformation

                    watchlistButton

                    overviewSection
                }
                .frame(
                    width: max(0, geometry.size.width - 40),
                    alignment: .leading
                )
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
            }
        }
        .background(CineTrackTheme.background)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
        .toolbarBackground(
            CineTrackTheme.background,
            for: .navigationBar
        )
        .toolbarBackground(.visible, for: .navigationBar)
    }

    // MARK: - Backdrop

    private func backdropImage(width: CGFloat) -> some View {

        AsyncImage(
            url: movie.backdropURL ?? movie.posterURL
        ) { image in

            image
                .resizable()
                .scaledToFill()

        } placeholder: {

            ZStack {
                CineTrackTheme.cardBackground

                Image(systemName: "film")
                    .font(.largeTitle)
                    .foregroundStyle(
                        CineTrackTheme.lightPurple
                    )
            }
        }
        .frame(width: width, height: 210)
        .clipped()
        .clipShape(
            RoundedRectangle(cornerRadius: 16)
        )
    }

    // MARK: - Movie Information

    private var movieInformation: some View {

        HStack(alignment: .top, spacing: 16) {

            AsyncImage(url: movie.posterURL) { image in

                image
                    .resizable()
                    .scaledToFill()

            } placeholder: {

                ZStack {
                    CineTrackTheme.cardBackground

                    Image(systemName: "film")
                        .foregroundStyle(
                            CineTrackTheme.lightPurple
                        )
                }
            }
            .frame(width: 100, height: 150)
            .clipped()
            .clipShape(
                RoundedRectangle(cornerRadius: 12)
            )

            VStack(alignment: .leading, spacing: 10) {

                Text(movie.title)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundStyle(
                        CineTrackTheme.textPrimary
                    )
                    .fixedSize(
                        horizontal: false,
                        vertical: true
                    )

                Text(movie.releaseYear)
                    .font(.subheadline)
                    .foregroundStyle(
                        CineTrackTheme.textSecondary
                    )

                HStack(spacing: 6) {

                    Image(systemName: "star.fill")

                    Text("\(movie.formattedRating) / 10")
                        .fontWeight(.semibold)
                }
                .foregroundStyle(CineTrackTheme.green)

                Text("\(movie.voteCount) TMDB ratings")
                    .font(.caption)
                    .foregroundStyle(
                        CineTrackTheme.textSecondary
                    )
            }

            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - Watchlist Button

    private var watchlistButton: some View {

        Button {

            toggleWatchlist()

        } label: {

            Label(
                isSaved
                    ? "Remove from Watchlist"
                    : "Add to Watchlist",

                systemImage: isSaved
                    ? "bookmark.slash.fill"
                    : "bookmark.fill"
            )
            .fontWeight(.bold)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(
                isSaved
                    ? CineTrackTheme.purple
                    : CineTrackTheme.green
            )
            .foregroundStyle(
                isSaved
                    ? Color.white
                    : CineTrackTheme.background
            )
            .clipShape(
                RoundedRectangle(cornerRadius: 12)
            )
        }
        .buttonStyle(.plain)
        .alert("Watchlist Error", isPresented: $showError) {

            Button("OK", role: .cancel) {}

        } message: {

            Text(errorMessage)
        }
    }
    // MARK: - Overview

    private var overviewSection: some View {

        VStack(alignment: .leading, spacing: 12) {

            Text("Overview")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundStyle(
                    CineTrackTheme.lightPurple
                )

            Text(
                movie.overview.isEmpty
                ? "No description available."
                : movie.overview
            )
            .font(.body)
            .foregroundStyle(
                CineTrackTheme.textSecondary
            )
            .lineSpacing(5)
            .fixedSize(
                horizontal: false,
                vertical: true
            )
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    private func toggleWatchlist() {

        if let savedMovie {

            modelContext.delete(savedMovie)

        } else {

            let newMovie = SavedMovie(movie: movie)

            modelContext.insert(newMovie)
        }

        do {

            try modelContext.save()

        } catch {

            modelContext.rollback()

            errorMessage = error.localizedDescription
            showError = true
        }
    }
}
