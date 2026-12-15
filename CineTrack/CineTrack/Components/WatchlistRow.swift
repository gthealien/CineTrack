import SwiftUI
import SwiftData

struct WatchlistRow: View {

    @Bindable var savedMovie: SavedMovie

    @Environment(\.modelContext)
    private var modelContext

    @State private var showDeleteConfirmation = false
    @State private var showError = false
    @State private var errorMessage = ""

    var body: some View {

        HStack(alignment: .top, spacing: 14) {

            NavigationLink {

                MovieDetailView(movie: savedMovie.movie)

            } label: {

                posterImage
            }
            .buttonStyle(.plain)

            VStack(alignment: .leading, spacing: 10) {

                HStack(alignment: .top) {

                    NavigationLink {

                        MovieDetailView(
                            movie: savedMovie.movie
                        )

                    } label: {

                        Text(savedMovie.title)
                            .font(.headline)
                            .foregroundStyle(.white)
                            .fixedSize(
                                horizontal: false,
                                vertical: true
                            )
                    }
                    .buttonStyle(.plain)

                    Spacer(minLength: 4)

                    Button {

                        showDeleteConfirmation = true

                    } label: {

                        Image(systemName: "trash")
                            .foregroundStyle(
                                CineTrackTheme.lightPurple
                            )
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Remove movie")
                }

                Text(savedMovie.movie.releaseYear)
                    .font(.caption)
                    .foregroundStyle(
                        CineTrackTheme.textSecondary
                    )

                HStack(spacing: 5) {

                    Image(systemName: "star.fill")

                    Text(
                        "\(savedMovie.movie.formattedRating) / 10 TMDB"
                    )
                }
                .font(.caption)
                .foregroundStyle(CineTrackTheme.green)

                watchedButton

                if savedMovie.isWatched {

                    Text("Your Rating")
                        .font(.caption)
                        .foregroundStyle(
                            CineTrackTheme.lightPurple
                        )

                    PersonalRatingView(
                        rating: $savedMovie.personalRating
                    )
                    .onChange(
                        of: savedMovie.personalRating
                    ) { _, _ in

                        saveChanges()
                    }

                    Text(
                        savedMovie.personalRating == 0
                            ? "Not rated"
                            : "\(savedMovie.personalRating) / 5 stars"
                    )
                    .font(.caption2)
                    .foregroundStyle(
                        CineTrackTheme.textSecondary
                    )
                }
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(CineTrackTheme.cardBackground)
        .clipShape(
            RoundedRectangle(cornerRadius: 16)
        )
        .confirmationDialog(
            "Remove \(savedMovie.title)?",
            isPresented: $showDeleteConfirmation,
            titleVisibility: .visible
        ) {

            Button("Remove Movie", role: .destructive) {

                modelContext.delete(savedMovie)
                saveChanges()
            }

            Button("Cancel", role: .cancel) {}
        }
        .alert("Unable to Save", isPresented: $showError) {

            Button("OK", role: .cancel) {}

        } message: {

            Text(errorMessage)
        }
    }

    // MARK: - Poster

    private var posterImage: some View {

        AsyncImage(
            url: savedMovie.movie.posterURL
        ) { image in

            image
                .resizable()
                .scaledToFill()

        } placeholder: {

            ZStack {

                CineTrackTheme.background

                Image(systemName: "film")
                    .foregroundStyle(
                        CineTrackTheme.lightPurple
                    )
            }
        }
        .frame(width: 95, height: 143)
        .clipped()
        .clipShape(
            RoundedRectangle(cornerRadius: 10)
        )
    }

    // MARK: - Watched Button

    private var watchedButton: some View {

        Button {

            savedMovie.isWatched.toggle()
            saveChanges()

        } label: {

            Label(
                savedMovie.isWatched
                    ? "Watched"
                    : "Mark as Watched",

                systemImage: savedMovie.isWatched
                    ? "checkmark.circle.fill"
                    : "eye"
            )
            .font(.caption)
            .fontWeight(.semibold)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
            .background(
                savedMovie.isWatched
                    ? CineTrackTheme.purple
                    : CineTrackTheme.green
            )
            .foregroundStyle(
                savedMovie.isWatched
                    ? Color.white
                    : CineTrackTheme.background
            )
            .clipShape(
                RoundedRectangle(cornerRadius: 8)
            )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Save Changes

    private func saveChanges() {

        do {

            try modelContext.save()

        } catch {

            modelContext.rollback()

            errorMessage = error.localizedDescription
            showError = true
        }
    }
}
