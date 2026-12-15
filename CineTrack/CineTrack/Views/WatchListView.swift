import SwiftUI
import SwiftData

struct WatchlistView: View {

    @Query(
        sort: \SavedMovie.dateAdded,
        order: .reverse
    )
    private var savedMovies: [SavedMovie]

    @State private var selectedFilter: WatchlistFilter = .all
    @AppStorage("watchlistSort")
    private var selectedSort: WatchlistSort = .recentlyAdded

    enum WatchlistFilter: String, CaseIterable {

        case all = "All"
        case unwatched = "Unwatched"
        case watched = "Watched"
    }
    
    enum WatchlistSort: String, CaseIterable {

        case recentlyAdded = "Recently Added"
        case oldestAdded = "Oldest Added"
        case titleAscending = "Title A–Z"
        case titleDescending = "Title Z–A"
        case highestTMDBRating = "Highest TMDB Rating"
        case highestPersonalRating = "Highest Personal Rating"

        var icon: String {

            switch self {

            case .recentlyAdded:
                return "clock"

            case .oldestAdded:
                return "clock.arrow.circlepath"

            case .titleAscending:
                return "textformat.abc"

            case .titleDescending:
                return "textformat.abc"

            case .highestTMDBRating:
                return "star.circle"

            case .highestPersonalRating:
                return "star.fill"
            }
        }
    }

    private var watchedCount: Int {

        savedMovies.filter {
            $0.isWatched
        }.count
    }

    private var unwatchedCount: Int {

        savedMovies.filter {
            !$0.isWatched
        }.count
    }
    
    private var averagePersonalRating: String {

        let ratedMovies = savedMovies.filter {
            $0.isWatched && $0.personalRating > 0
        }

        guard !ratedMovies.isEmpty else {
            return "—"
        }

        let total = ratedMovies.reduce(0) {
            $0 + $1.personalRating
        }

        let average = Double(total) /
            Double(ratedMovies.count)

        return String(format: "%.1f", average)
    }

    private var filteredMovies: [SavedMovie] {

        let movies: [SavedMovie]

        // Filter movies first

        switch selectedFilter {

        case .all:
            movies = savedMovies

        case .unwatched:
            movies = savedMovies.filter {
                !$0.isWatched
            }

        case .watched:
            movies = savedMovies.filter {
                $0.isWatched
            }
        }

        // Sort the filtered movies

        switch selectedSort {

        case .recentlyAdded:

            return movies.sorted {
                $0.dateAdded > $1.dateAdded
            }

        case .oldestAdded:

            return movies.sorted {
                $0.dateAdded < $1.dateAdded
            }

        case .titleAscending:

            return movies.sorted {
                $0.title.localizedCaseInsensitiveCompare(
                    $1.title
                ) == .orderedAscending
            }

        case .titleDescending:

            return movies.sorted {
                $0.title.localizedCaseInsensitiveCompare(
                    $1.title
                ) == .orderedDescending
            }

        case .highestTMDBRating:

            return movies.sorted {
                $0.voteAverage > $1.voteAverage
            }

        case .highestPersonalRating:

            return movies.sorted {
                $0.personalRating > $1.personalRating
            }
        }
    }

    var body: some View {

        NavigationStack {

            GeometryReader { geometry in

                ScrollView {

                    VStack(alignment: .leading, spacing: 24) {

                        header

                        statisticsSection

                        filterSection
                        
                        sortingSection

                        if filteredMovies.isEmpty {

                            emptyWatchlist

                        } else {

                            movieList
                        }
                    }
                    .frame(
                        width: max(
                            0,
                            geometry.size.width - 40
                        ),
                        alignment: .leading
                    )
                    .padding(.horizontal, 20)
                    .padding(.vertical, 16)
                }
            }
            .background(CineTrackTheme.background)
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    // MARK: - Header

    private var header: some View {

        VStack(alignment: .leading, spacing: 8) {

            Text("My Watchlist")
                .font(.largeTitle)
                .fontWeight(.heavy)
                .foregroundStyle(CineTrackTheme.green)

            Text("Keep track of your movie journey.")
                .font(.subheadline)
                .foregroundStyle(
                    CineTrackTheme.textSecondary
                )
        }
    }

    // MARK: - Statistics

    private var statisticsSection: some View {

        LazyVGrid(
            columns: [
                GridItem(.flexible(), spacing: 12),
                GridItem(.flexible(), spacing: 12)
            ],
            spacing: 12
        ) {

            statisticCard(
                title: "Saved",
                value: "\(savedMovies.count)",
                icon: "bookmark.fill"
            )

            statisticCard(
                title: "Watched",
                value: "\(watchedCount)",
                icon: "checkmark.circle.fill"
            )

            statisticCard(
                title: "Unwatched",
                value: "\(unwatchedCount)",
                icon: "eye"
            )

            statisticCard(
                title: "Average Rating",
                value: averagePersonalRating,
                icon: "star.fill"
            )
        }
    }

    private func statisticCard(
        title: String,
        value: String,
        icon: String
    ) -> some View {

        VStack(spacing: 8) {

            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(
                    CineTrackTheme.lightPurple
                )

            Text(value)
                .font(.title)
                .fontWeight(.bold)
                .foregroundStyle(
                    CineTrackTheme.green
                )

            Text(title)
                .font(.caption)
                .foregroundStyle(
                    CineTrackTheme.textSecondary
                )
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(
            CineTrackTheme.cardBackground
        )
        .clipShape(
            RoundedRectangle(cornerRadius: 14)
        )
    }

    // MARK: - Filters

    private var filterSection: some View {

        HStack(spacing: 5) {

            ForEach(
                WatchlistFilter.allCases,
                id: \.self
            ) { filter in

                Button {

                    withAnimation(.easeInOut(duration: 0.2)) {

                        selectedFilter = filter
                    }

                } label: {

                    Text(filter.rawValue)
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(
                            selectedFilter == filter
                                ? CineTrackTheme.purple
                                : Color.clear
                        )
                        .foregroundStyle(
                            selectedFilter == filter
                                ? Color.white
                                : CineTrackTheme.textSecondary
                        )
                        .clipShape(
                            RoundedRectangle(
                                cornerRadius: 10
                            )
                        )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(5)
        .background(CineTrackTheme.cardBackground)
        .clipShape(
            RoundedRectangle(cornerRadius: 14)
        )
    }

    // MARK: - Movie List

    private var movieList: some View {

        LazyVStack(spacing: 16) {

            ForEach(filteredMovies) { savedMovie in

                WatchlistRow(
                    savedMovie: savedMovie
                )
            }
        }
    }

    // MARK: - Empty State

    private var emptyWatchlist: some View {

        VStack(spacing: 16) {

            Image(systemName: "bookmark.slash")
                .font(.system(size: 55))
                .foregroundStyle(
                    CineTrackTheme.purple
                )

            Text(
                savedMovies.isEmpty
                    ? "Your Watchlist is Empty"
                    : "No \(selectedFilter.rawValue) Movies"
            )
            .font(.title2)
            .fontWeight(.bold)
            .foregroundStyle(
                CineTrackTheme.lightPurple
            )
            .multilineTextAlignment(.center)

            Text(
                savedMovies.isEmpty
                    ? "Discover movies and add them to your watchlist to start your collection."
                    : "Movies matching this filter will appear here."
            )
            .font(.subheadline)
            .foregroundStyle(
                CineTrackTheme.textSecondary
            )
            .multilineTextAlignment(.center)
            .padding(.horizontal, 20)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 60)
    }
    
    // MARK: - Sorting Menu

    private var sortingSection: some View {

        HStack {

            Text(
                "\(filteredMovies.count) " +
                (filteredMovies.count == 1 ? "movie" : "movies")
            )
            .font(.subheadline)
            .foregroundStyle(
                CineTrackTheme.textSecondary
            )

            Spacer()

            Menu {

                ForEach(
                    WatchlistSort.allCases,
                    id: \.self
                ) { sort in

                    Button {

                        withAnimation(.easeInOut(duration: 0.2)) {

                            selectedSort = sort
                        }

                    } label: {

                        Label(
                            sort.rawValue,
                            systemImage: selectedSort == sort
                                ? "checkmark"
                                : sort.icon
                        )
                    }
                }

            } label: {

                HStack(spacing: 6) {

                    Image(systemName: "arrow.up.arrow.down")

                    Text(selectedSort.rawValue)
                        .lineLimit(1)

                    Image(systemName: "chevron.down")
                        .font(.caption2)
                }
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundStyle(
                    CineTrackTheme.green
                )
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
                .background(
                    CineTrackTheme.cardBackground
                )
                .clipShape(
                    RoundedRectangle(cornerRadius: 10)
                )
            }
        }
    }
}

#Preview {

    WatchlistView()
        .modelContainer(
            for: SavedMovie.self,
            inMemory: true
        )
        .preferredColorScheme(.dark)
}
