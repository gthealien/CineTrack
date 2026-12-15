import SwiftUI

struct SearchView: View {

    @StateObject private var viewModel = SearchViewModel()

    @FocusState private var isSearchFocused: Bool

    @State private var retryCount = 0

    var body: some View {

        NavigationStack {

            GeometryReader { geometry in

                let cardWidth = max(
                    0,
                    (geometry.size.width - 56) / 2
                )

                VStack(alignment: .leading, spacing: 20) {

                    header

                    searchBar

                    if isSearchEmpty {

                        emptySearchView

                    } else if viewModel.isLoading {

                        loadingView

                    } else if let error = viewModel.errorMessage {

                        errorView(message: error)

                    } else if viewModel.hasSearched {

                        if viewModel.movies.isEmpty {

                            noResultsView

                        } else {

                            resultsGrid(cardWidth: cardWidth)
                        }

                    } else {

                        Spacer()
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
                .frame(
                    maxWidth: .infinity,
                    maxHeight: .infinity,
                    alignment: .topLeading
                )
            }
            .background(CineTrackTheme.background)
            .toolbar(.hidden, for: .navigationBar)
            .task(id: searchTaskID) {

                await viewModel.searchMovies(
                    query: viewModel.searchText
                )
            }
        }
    }

    private var isSearchEmpty: Bool {

        viewModel.searchText
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .isEmpty
    }

    private var searchTaskID: String {

        "\(retryCount):\(viewModel.searchText)"
    }

    // MARK: - Header

    private var header: some View {

        VStack(alignment: .leading, spacing: 8) {

            Text("Search Movies")
                .font(.largeTitle)
                .fontWeight(.heavy)
                .foregroundStyle(CineTrackTheme.green)

            Text("Find something worth watching.")
                .font(.subheadline)
                .foregroundStyle(
                    CineTrackTheme.textSecondary
                )
        }
    }

    // MARK: - Search Bar

    private var searchBar: some View {

        HStack(spacing: 12) {

            Image(systemName: "magnifyingglass")
                .foregroundStyle(
                    CineTrackTheme.lightPurple
                )

            TextField(
                "Search for a movie...",
                text: $viewModel.searchText
            )
            .foregroundStyle(.white)
            .autocorrectionDisabled()
            .focused($isSearchFocused)
            .submitLabel(.search)
            .onSubmit {
                isSearchFocused = false
            }

            if !viewModel.searchText.isEmpty {

                Button {

                    viewModel.clearSearch()

                } label: {

                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(
                            CineTrackTheme.lightPurple
                        )
                }
                .accessibilityLabel("Clear search")
            }
        }
        .padding(16)
        .background(CineTrackTheme.cardBackground)
        .clipShape(
            RoundedRectangle(cornerRadius: 14)
        )
        .overlay {

            RoundedRectangle(cornerRadius: 14)
                .stroke(
                    CineTrackTheme.purple.opacity(0.6),
                    lineWidth: 1
                )
        }
    }

    // MARK: - Search Results

    private func resultsGrid(
        cardWidth: CGFloat
    ) -> some View {

        ScrollView {

            VStack(alignment: .leading, spacing: 16) {

                HStack {

                    Text("Search Results")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundStyle(
                            CineTrackTheme.lightPurple
                        )

                    Spacer()

                    Text("\(viewModel.movies.count) movies")
                        .font(.caption)
                        .foregroundStyle(
                            CineTrackTheme.textSecondary
                        )
                }

                LazyVGrid(
                    columns: [
                        GridItem(.flexible(), spacing: 16),
                        GridItem(.flexible(), spacing: 16)
                    ],
                    alignment: .center,
                    spacing: 24
                ) {

                    ForEach(viewModel.movies) { movie in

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
            .padding(.bottom, 20)
        }
        .scrollDismissesKeyboard(.interactively)
    }

    // MARK: - Empty Search

    private var emptySearchView: some View {

        VStack(spacing: 16) {

            Image(systemName: "film.stack")
                .font(.system(size: 65))
                .foregroundStyle(CineTrackTheme.purple)

            Text("Discover Something New")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundStyle(
                    CineTrackTheme.lightPurple
                )

            Text(
                "Search for your favorite movies or find something new to add to your watchlist."
            )
            .font(.subheadline)
            .foregroundStyle(
                CineTrackTheme.textSecondary
            )
            .multilineTextAlignment(.center)
            .padding(.horizontal, 24)

            Text("Try searching for:")
                .font(.caption)
                .foregroundStyle(
                    CineTrackTheme.textSecondary
                )
                .padding(.top, 12)

            HStack(spacing: 8) {

                suggestionButton("Scooby-Doo")
                suggestionButton("Coraline")
                suggestionButton("Dune")
            }
        }
        .frame(
            maxWidth: .infinity,
            maxHeight: .infinity
        )
    }

    // MARK: - Search Suggestions

    private func suggestionButton(
        _ title: String
    ) -> some View {

        Button {

            viewModel.searchText = title
            isSearchFocused = false

        } label: {

            Text(title)
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundStyle(CineTrackTheme.green)
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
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
        .buttonStyle(.plain)
    }

    // MARK: - Loading

    private var loadingView: some View {

        VStack(spacing: 16) {

            ProgressView()
                .tint(CineTrackTheme.green)
                .scaleEffect(1.5)

            Text("Searching for movies...")
                .font(.subheadline)
                .foregroundStyle(
                    CineTrackTheme.textSecondary
                )
        }
        .frame(
            maxWidth: .infinity,
            maxHeight: .infinity
        )
    }

    // MARK: - No Results

    private var noResultsView: some View {

        VStack(spacing: 16) {

            Image(systemName: "magnifyingglass")
                .font(.system(size: 55))
                .foregroundStyle(CineTrackTheme.purple)

            Text("No Movies Found")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundStyle(
                    CineTrackTheme.lightPurple
                )

            Text(
                "Try a different movie title or check your spelling."
            )
            .font(.subheadline)
            .foregroundStyle(
                CineTrackTheme.textSecondary
            )
            .multilineTextAlignment(.center)
        }
        .frame(
            maxWidth: .infinity,
            maxHeight: .infinity
        )
    }

    // MARK: - Error

    private func errorView(
        message: String
    ) -> some View {

        VStack(spacing: 16) {

            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: 45))
                .foregroundStyle(CineTrackTheme.green)

            Text("Search Failed")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundStyle(
                    CineTrackTheme.lightPurple
                )

            Text(message)
                .font(.subheadline)
                .foregroundStyle(
                    CineTrackTheme.textSecondary
                )
                .multilineTextAlignment(.center)

            Button {

                retryCount += 1

            } label: {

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
        }
        .frame(
            maxWidth: .infinity,
            maxHeight: .infinity
        )
    }
}

#Preview {
    SearchView()
        .preferredColorScheme(.dark)
}
