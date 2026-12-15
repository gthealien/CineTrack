import SwiftUI

struct GenreFilterView: View {

    @Binding var selectedGenre: Genre

    var body: some View {

        ScrollView(.horizontal, showsIndicators: false) {

            HStack(spacing: 10) {

                ForEach(Genre.allGenres) { genre in

                    Button {

                        selectedGenre = genre

                    } label: {

                        HStack(spacing: 6) {

                            Image(systemName: genre.icon)
                                .font(.caption)

                            Text(genre.name)
                                .font(.subheadline)
                                .fontWeight(.semibold)
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .foregroundStyle(
                            selectedGenre == genre
                                ? CineTrackTheme.background
                                : CineTrackTheme.lightPurple
                        )
                        .background(
                            selectedGenre == genre
                                ? CineTrackTheme.green
                                : CineTrackTheme.cardBackground
                        )
                        .clipShape(Capsule())
                        .overlay {

                            Capsule()
                                .stroke(
                                    selectedGenre == genre
                                        ? Color.clear
                                        : CineTrackTheme.purple,
                                    lineWidth: 1
                                )
                        }
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(
                        selectedGenre == genre
                            ? .isSelected
                            : []
                    )
                }
            }
        }
    }
}
