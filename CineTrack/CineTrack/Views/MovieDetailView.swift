import SwiftUI
import SwiftData

struct MovieDetailView: View {

    let movie: Movie
    @StateObject private var viewModel = MovieDetailViewModel()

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

                    additionalMovieInformation

                    watchlistButton

                    if let trailerURL = viewModel.trailer?.youtubeURL {

                        trailerButton(url: trailerURL)
                    }

                    overviewSection

                    if viewModel.isLoading {

                        ProgressView()
                            .tint(CineTrackTheme.green)
                            .frame(maxWidth: .infinity)

                    } else if let error = viewModel.errorMessage {

                        Text(error)
                            .font(.caption)
                            .foregroundStyle(
                                CineTrackTheme.textSecondary
                            )
                    }

                    if !viewModel.recommendations.isEmpty {

                        recommendationsSection
                    }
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
        .task(id: movie.id) {

            await viewModel.loadMovieDetails(
                movieID: movie.id
            )
        }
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
    // MARK: - Additional Movie Information

    private var additionalMovieInformation: some View {

        VStack(alignment: .leading, spacing: 16) {

            if let tagline = viewModel.details?.tagline,
               !tagline.isEmpty {

                Text("\"\(tagline)\"")
                    .font(.subheadline)
                    .italic()
                    .foregroundStyle(
                        CineTrackTheme.lightPurple
                    )
            }

            HStack(spacing: 12) {

                informationCard(
                    title: "Runtime",
                    value: viewModel.details?.formattedRuntime ?? "—",
                    icon: "clock"
                )

                informationCard(
                    title: "Release Date",
                    value: movie.formattedReleaseDate,
                    icon: "calendar"
                )
            }

            if let genres = viewModel.details?.genres,
               !genres.isEmpty {

                Text("Genres")
                    .font(.headline)
                    .foregroundStyle(
                        CineTrackTheme.lightPurple
                    )

                ScrollView(.horizontal, showsIndicators: false) {

                    HStack(spacing: 8) {

                        ForEach(genres) { genre in

                            Text(genre.name)
                                .font(.caption)
                                .fontWeight(.semibold)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 9)
                                .foregroundStyle(
                                    CineTrackTheme.green
                                )
                                .background(
                                    CineTrackTheme.cardBackground
                                )
                                .clipShape(Capsule())
                                .overlay {

                                    Capsule()
                                        .stroke(
                                            CineTrackTheme.purple,
                                            lineWidth: 1
                                        )
                                }
                        }
                    }
                }
            }
        }
    }
    
    private func informationCard(
        title: String,
        value: String,
        icon: String
    ) -> some View {

        VStack(spacing: 8) {

            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(CineTrackTheme.green)

            Text(value)
                .font(.subheadline)
                .fontWeight(.bold)
                .foregroundStyle(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.7)

            Text(title)
                .font(.caption)
                .foregroundStyle(CineTrackTheme.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .padding(.horizontal, 8)
        .background(CineTrackTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
    
    // MARK: - Trailer Button

    private func trailerButton(url: URL) -> some View {

        Link(destination: url) {

            Label(
                "Watch Trailer",
                systemImage: "play.circle.fill"
            )
            .fontWeight(.bold)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .foregroundStyle(
                CineTrackTheme.green
            )
            .background(
                CineTrackTheme.cardBackground
            )
            .clipShape(
                RoundedRectangle(cornerRadius: 12)
            )
            .overlay {

                RoundedRectangle(cornerRadius: 12)
                    .stroke(
                        CineTrackTheme.green,
                        lineWidth: 1
                    )
            }
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - Recommendations

    private var recommendationsSection: some View {

        VStack(alignment: .leading, spacing: 16) {

            HStack(spacing: 8) {

                Image(systemName: "sparkles")
                    .foregroundStyle(
                        CineTrackTheme.green
                    )

                Text("You May Also Like")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundStyle(
                        CineTrackTheme.lightPurple
                    )
            }

            ScrollView(.horizontal, showsIndicators: false) {

                LazyHStack(alignment: .top, spacing: 14) {

                    ForEach(viewModel.recommendations) { movie in

                        NavigationLink {

                            MovieDetailView(movie: movie)

                        } label: {

                            MovieCard(movie: movie)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }
}
