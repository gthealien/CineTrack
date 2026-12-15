import SwiftUI

struct PersonalRatingView: View {

    @Binding var rating: Int

    var body: some View {

        HStack(spacing: 6) {

            ForEach(1...5, id: \.self) { star in

                Button {

                    rating = rating == star ? 0 : star

                } label: {

                    Image(
                        systemName: star <= rating
                            ? "star.fill"
                            : "star"
                    )
                    .font(.system(size: 20))
                    .foregroundStyle(
                        star <= rating
                            ? CineTrackTheme.green
                            : CineTrackTheme.lightPurple
                    )
                }
                .buttonStyle(.plain)
                .accessibilityLabel(
                    "Rate \(star) out of 5 stars"
                )
                .accessibilityAddTraits(
                    star == rating ? .isSelected : []
                )
            }
        }
    }
}
