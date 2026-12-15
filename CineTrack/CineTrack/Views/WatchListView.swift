import SwiftUI
import SwiftData

struct WatchlistView: View {

    @Query(
        sort: \SavedMovie.dateAdded,
        order: .reverse
    )
    private var savedMovies: [SavedMovie]

    @State private var selectedFilter: WatchlistFilter = .all

    enum WatchlistFilter: String, CaseIterable {

        case all = "All"
        case unwatched = "Unwatched"
        case watched = "Watched"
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

    private var filteredMovies: [SavedMovie] {

        switch selectedFilter {

        case .all:
            return savedMovies

        case .unwatched:
            return savedMovies.filter {
                !$0.isWatched
            }

        case .watched:
            return savedMovies.filter {
                $0.isWatched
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

        HStack(spacing: 10) {

            statisticCard(
                title: "Saved",
                count: savedMovies.count,
                icon: "bookmark.fill"
            )

            statisticCard(
                title: "Watched",
                count: watchedCount,
                icon: "checkmark.circle.fill"
            )

            statisticCard(
                title: "Unwatched",
                count: unwatchedCount,
                icon: "eye"
            )
        }
    }

    private func statisticCard(
        title: String,
        count: Int,
        icon: String
    ) -> some View {

        VStack(spacing: 8) {

            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(
                    CineTrackTheme.lightPurple
                )

            Text("\(count)")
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
        .background(CineTrackTheme.cardBackground)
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
}

#Preview {

    WatchlistView()
        .modelContainer(
            for: SavedMovie.self,
            inMemory: true
        )
        .preferredColorScheme(.dark)
}
