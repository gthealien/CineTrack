import SwiftUI

struct DiscoverView: View {

    @State private var trendingMovies: [Movie] = []
    @State private var popularMovies: [Movie] = []

    @State private var isLoading = true
    @State private var errorMessage: String?

    var body: some View {

        NavigationStack {
            ScrollView {

                VStack(alignment: .leading, spacing: 28) {

                    header

                    if isLoading {

                        loadingView

                    } else if let errorMessage {

                        errorView(message: errorMessage)

                    } else {

                        if let featuredMovie = trendingMovies.first {

                            featuredSection(movie: featuredMovie)
                        }

                        movieSection(
                            title: "Trending This Week",
                            movies: trendingMovies
                        )

                        movieSection(
                            title: "Popular Movies",
                            movies: popularMovies
                        )
                    }

                    attribution
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .background(CineTrackTheme.background)
            .toolbar(.hidden, for: .navigationBar)
            .task {
                if trendingMovies.isEmpty {
                    await loadMovies()
                }
            }
            .refreshable {
                await loadMovies()
            }
        }
    }

    // MARK: - Header

    private var header: some View {

        VStack(alignment: .leading, spacing: 8) {

            HStack(spacing: 10) {

                Image(systemName: "film.stack")
                    .font(.system(size: 30))
                    .foregroundStyle(CineTrackTheme.green)

                Text("CineTrack")
                    .font(.largeTitle)
                    .fontWeight(.heavy)
                    .foregroundStyle(CineTrackTheme.green)
            }

            Text("Discover your next favorite movie.")
                .font(.subheadline)
                .foregroundStyle(
                    CineTrackTheme.textSecondary
                )
        }
    }

    // MARK: - Featured Movie

    private func featuredSection(movie: Movie) -> some View {

        VStack(alignment: .leading, spacing: 12) {

            Text("Featured Movie")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundStyle(
                    CineTrackTheme.lightPurple
                )

            NavigationLink {

                MovieDetailView(movie: movie)

            } label: {

                VStack(alignment: .leading, spacing: 0) {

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
                    .frame(height: 200)
                    .frame(maxWidth: .infinity)
                    .clipped()

                    VStack(alignment: .leading, spacing: 12) {

                        Text(movie.title)
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundStyle(.white)

                        HStack {

                            Image(systemName: "star.fill")

                            Text("\(movie.formattedRating) / 10")

                            Spacer()

                            Text(movie.releaseYear)
                                .foregroundStyle(
                                    CineTrackTheme.textSecondary
                                )
                        }
                        .foregroundStyle(CineTrackTheme.green)

                        Text(movie.overview)
                            .font(.subheadline)
                            .foregroundStyle(
                                CineTrackTheme.textSecondary
                            )
                            .lineLimit(2)

                        Text("View Details")
                            .fontWeight(.bold)
                            .frame(maxWidth: .infinity)
                            .padding(12)
                            .background(CineTrackTheme.green)
                            .foregroundStyle(
                                CineTrackTheme.background
                            )
                            .clipShape(
                                RoundedRectangle(cornerRadius: 10)
                            )
                    }
                    .padding()
                }
                .background(CineTrackTheme.cardBackground)
                .clipShape(
                    RoundedRectangle(cornerRadius: 16)
                )
            }
            .buttonStyle(.plain)
        }
    }

    // MARK: - Movie Sections

    private func movieSection(
        title: String,
        movies: [Movie]
    ) -> some View {

        VStack(alignment: .leading, spacing: 14) {

            Text(title)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundStyle(
                    CineTrackTheme.lightPurple
                )

            ScrollView(.horizontal, showsIndicators: false) {

                LazyHStack(alignment: .top, spacing: 16) {

                    ForEach(movies) { movie in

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

    // MARK: - Loading

    private var loadingView: some View {

        VStack(spacing: 16) {

            ProgressView()
                .tint(CineTrackTheme.green)
                .scaleEffect(1.5)

            Text("Discovering movies...")
                .foregroundStyle(
                    CineTrackTheme.textSecondary
                )
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 60)
    }

    // MARK: - Error Handling

    private func errorView(message: String) -> some View {

        VStack(spacing: 16) {

            Image(systemName: "exclamationmark.triangle")
                .font(.largeTitle)
                .foregroundStyle(CineTrackTheme.green)

            Text("Unable to Load Movies")
                .font(.headline)
                .foregroundStyle(.white)

            Text(message)
                .font(.subheadline)
                .foregroundStyle(
                    CineTrackTheme.textSecondary
                )
                .multilineTextAlignment(.center)

            Button {

                Task {
                    await loadMovies()
                }

            } label: {

                Text("Try Again")
                    .fontWeight(.bold)
                    .padding()
                    .background(CineTrackTheme.green)
                    .foregroundStyle(
                        CineTrackTheme.background
                    )
                    .clipShape(
                        RoundedRectangle(cornerRadius: 10)
                    )
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
    }

    // MARK: - Attribution

    private var attribution: some View {

        Text(
            "This product uses the TMDB API but is not endorsed or certified by TMDB."
        )
        .font(.caption2)
        .foregroundStyle(CineTrackTheme.textSecondary)
        .padding(.vertical)
    }

    // MARK: - API

    @MainActor
    private func loadMovies() async {

        isLoading = true
        errorMessage = nil

        defer {
            isLoading = false
        }

        do {

            async let trending = TMDBService.shared
                .fetchTrendingMovies()

            async let popular = TMDBService.shared
                .fetchPopularMovies()

            let (trendingResults, popularResults) =
                try await (trending, popular)

            trendingMovies = trendingResults
            popularMovies = popularResults

        } catch {

            errorMessage = error.localizedDescription
        }
    }
}

#Preview {
    DiscoverView()
        .preferredColorScheme(.dark)
}
