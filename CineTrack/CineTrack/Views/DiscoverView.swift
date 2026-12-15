import SwiftUI

struct DiscoverView: View {

    @StateObject private var viewModel = DiscoverViewModel()
    @State private var showAbout = false

    var body: some View {

        NavigationStack {

            GeometryReader { geometry in

                let contentWidth = max(
                    0,
                    geometry.size.width - 40
                )

                ScrollView {

                    VStack(alignment: .leading, spacing: 28) {

                        header

                        if viewModel.isLoading {

                            loadingView

                        } else if let error = viewModel.errorMessage {

                            errorView(message: error) {

                                Task {
                                    await viewModel.loadMovies()
                                }
                            }

                        } else {

                            if let featured = viewModel.trendingMovies.first {

                                featuredMovie(
                                    movie: featured,
                                    width: contentWidth
                                )
                            }

                            genreSection

                            if viewModel.selectedGenre.id == 0 {

                                allMovieSections

                            } else {

                                genreResults(
                                    width: contentWidth
                                )
                            }
                        }

                        attribution
                    }
                    .frame(
                        width: contentWidth,
                        alignment: .leading
                    )
                    .padding(.horizontal, 20)
                    .padding(.vertical, 16)
                }
            }
            .background(CineTrackTheme.background)
            .toolbar(.hidden, for: .navigationBar)
            .sheet(isPresented: $showAbout) {

                AboutView()
            }
            .task {

                if viewModel.trendingMovies.isEmpty {

                    await viewModel.loadMovies()
                }
            }
            .task(id: viewModel.selectedGenre.id) {

                await viewModel.loadGenreMovies(
                    genre: viewModel.selectedGenre
                )
            }
            .refreshable {

                await viewModel.loadMovies()

                await viewModel.loadGenreMovies(
                    genre: viewModel.selectedGenre
                )
            }
        }
    }

    // MARK: - Header

    private var header: some View {

        VStack(alignment: .leading, spacing: 8) {

            HStack(spacing: 10) {

                Image(systemName: "film.stack")
                    .font(.largeTitle)

                Text("CineTrack")
                    .font(.largeTitle)
                    .fontWeight(.heavy)

                Spacer()

                Button {

                    showAbout = true

                } label: {

                    Image(systemName: "info.circle")
                        .font(.title2)
                        .foregroundStyle(
                            CineTrackTheme.lightPurple
                        )
                        .frame(width: 44, height: 44)
                        .background(
                            CineTrackTheme.cardBackground
                        )
                        .clipShape(Circle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("About CineTrack")
            }
            .foregroundStyle(CineTrackTheme.green)

            Text("Discover your next favorite movie.")
                .font(.subheadline)
                .foregroundStyle(
                    CineTrackTheme.textSecondary
                )
        }
    }

    // MARK: - Featured Movie

    private func featuredMovie(
        movie: Movie,
        width: CGFloat
    ) -> some View {

        NavigationLink {

            MovieDetailView(movie: movie)

        } label: {

            VStack(alignment: .leading, spacing: 0) {

                CachedAsyncImage(
                    url: movie.backdropURL ?? movie.posterURL
                )
                .frame(width: width, height: 210)
                .clipped()
                .overlay(alignment: .topLeading) {

                    Text("FEATURED")
                        .font(.caption2)
                        .fontWeight(.heavy)
                        .padding(8)
                        .background(CineTrackTheme.green)
                        .foregroundStyle(
                            CineTrackTheme.background
                        )
                        .clipShape(Capsule())
                        .padding(12)
                }

                VStack(alignment: .leading, spacing: 12) {

                    Text(movie.title)
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundStyle(.white)

                    HStack(spacing: 12) {

                        Label(
                            movie.formattedRating,
                            systemImage: "star.fill"
                        )
                        .foregroundStyle(
                            CineTrackTheme.green
                        )

                        Text(movie.releaseYear)
                            .foregroundStyle(
                                CineTrackTheme.textSecondary
                            )
                    }
                    .font(.subheadline)

                    Text(movie.overview)
                        .font(.subheadline)
                        .foregroundStyle(
                            CineTrackTheme.textSecondary
                        )
                        .lineLimit(3)
                        .multilineTextAlignment(.leading)

                    Label(
                        "View Details",
                        systemImage: "arrow.right"
                    )
                    .fontWeight(.bold)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(CineTrackTheme.green)
                    .foregroundStyle(
                        CineTrackTheme.background
                    )
                    .clipShape(
                        RoundedRectangle(cornerRadius: 10)
                    )
                }
                .padding(16)
            }
            .frame(width: width)
            .background(CineTrackTheme.cardBackground)
            .clipShape(
                RoundedRectangle(cornerRadius: 18)
            )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Genre Section

    private var genreSection: some View {

        VStack(alignment: .leading, spacing: 14) {

            Text("Browse by Genre")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundStyle(
                    CineTrackTheme.lightPurple
                )

            GenreFilterView(
                selectedGenre: $viewModel.selectedGenre
            )
        }
    }

    // MARK: - All Movie Categories

    private var allMovieSections: some View {

        VStack(alignment: .leading, spacing: 28) {

            movieSection(
                title: "Trending This Week",
                icon: "flame.fill",
                movies: viewModel.trendingMovies
            )

            movieSection(
                title: "Popular Movies",
                icon: "heart.fill",
                movies: viewModel.popularMovies
            )

            movieSection(
                title: "Now Playing",
                icon: "play.circle.fill",
                movies: viewModel.nowPlayingMovies
            )

            movieSection(
                title: "Coming Soon",
                icon: "calendar",
                movies: viewModel.upcomingMovies,
                showReleaseDate: true
            )

            movieSection(
                title: "Top Rated",
                icon: "star.fill",
                movies: viewModel.topRatedMovies
            )
        }
    }

    // MARK: - Reusable Movie Section

    private func movieSection(
        title: String,
        icon: String,
        movies: [Movie],
        showReleaseDate: Bool = false
    ) -> some View {

        VStack(alignment: .leading, spacing: 14) {

            HStack(spacing: 8) {

                Image(systemName: icon)
                    .foregroundStyle(
                        CineTrackTheme.green
                    )

                Text(title)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundStyle(
                        CineTrackTheme.lightPurple
                    )
            }

            if movies.isEmpty {

                Text("No movies available.")
                    .font(.subheadline)
                    .foregroundStyle(
                        CineTrackTheme.textSecondary
                    )

            } else {

                ScrollView(
                    .horizontal,
                    showsIndicators: false
                ) {

                    LazyHStack(alignment: .top, spacing: 14) {

                        ForEach(movies) { movie in

                            NavigationLink {

                                MovieDetailView(movie: movie)

                            } label: {

                                MovieCard(
                                    movie: movie,
                                    showReleaseDate: showReleaseDate
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
        }
    }

    // MARK: - Genre Results

    private func genreResults(
        width: CGFloat
    ) -> some View {

        VStack(alignment: .leading, spacing: 16) {

            Text("\(viewModel.selectedGenre.name) Movies")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundStyle(
                    CineTrackTheme.lightPurple
                )

            if viewModel.isGenreLoading {

                loadingView

            } else if let error = viewModel.genreError {

                errorView(message: error) {

                    Task {

                        await viewModel.loadGenreMovies(
                            genre: viewModel.selectedGenre
                        )
                    }
                }

            } else if viewModel.genreMovies.isEmpty {

                Text("No movies found for this genre.")
                    .foregroundStyle(
                        CineTrackTheme.textSecondary
                    )
                    .padding(.vertical, 30)

            } else {

                let cardWidth = max(0, (width - 16) / 2)

                LazyVGrid(
                    columns: [
                        GridItem(.flexible(), spacing: 16),
                        GridItem(.flexible(), spacing: 16)
                    ],
                    spacing: 24
                ) {

                    ForEach(viewModel.genreMovies) { movie in

                        NavigationLink {

                            MovieDetailView(movie: movie)

                        } label: {

                            MovieCard(
                                movie: movie,
                                width: cardWidth
                            )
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

            Text("Loading movies...")
                .foregroundStyle(
                    CineTrackTheme.textSecondary
                )
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 60)
    }

    // MARK: - Error

    private func errorView(
        message: String,
        retry: @escaping () -> Void
    ) -> some View {

        VStack(spacing: 16) {

            Image(systemName: "exclamationmark.triangle")
                .font(.largeTitle)
                .foregroundStyle(CineTrackTheme.green)

            Text("Unable to Load Movies")
                .font(.headline)
                .foregroundStyle(
                    CineTrackTheme.lightPurple
                )

            Text(message)
                .font(.subheadline)
                .multilineTextAlignment(.center)
                .foregroundStyle(
                    CineTrackTheme.textSecondary
                )

            Button(action: retry) {

                Text("Try Again")
                    .fontWeight(.bold)
                    .padding()
                    .background(CineTrackTheme.green)
                    .foregroundStyle(
                        CineTrackTheme.background
                    )
                    .clipShape(
                        RoundedRectangle(cornerRadius: 12)
                    )
            }
            .buttonStyle(.plain)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 30)
    }

    // MARK: - TMDB Attribution

    private var attribution: some View {

        Text(
            "This product uses the TMDB API but is not endorsed or certified by TMDB."
        )
        .font(.caption2)
        .foregroundStyle(
            CineTrackTheme.textSecondary
        )
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
    }
}

#Preview {

    DiscoverView()
        .preferredColorScheme(.dark)
}
