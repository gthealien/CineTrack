import SwiftUI

struct AboutView: View {

    @Environment(\.dismiss) private var dismiss

    private var appVersion: String {
        Bundle.main.object(
            forInfoDictionaryKey: "CFBundleShortVersionString"
        ) as? String ?? "1.0"
    }

    var body: some View {

        NavigationStack {

            ScrollView {

                VStack(spacing: 24) {

                    brandingSection

                    aboutSection

                    developmentSection

                    attributionSection
                }
                .padding(20)
                .frame(maxWidth: .infinity)
            }
            .background(CineTrackTheme.background)
            .navigationTitle("About CineTrack")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {

                ToolbarItem(placement: .topBarTrailing) {

                    Button("Done") {
                        dismiss()
                    }
                    .fontWeight(.semibold)
                    .foregroundStyle(CineTrackTheme.green)
                }
            }
            .toolbarBackground(
                CineTrackTheme.background,
                for: .navigationBar
            )
            .toolbarBackground(
                .visible,
                for: .navigationBar
            )
        }
        .preferredColorScheme(.dark)
    }

    // MARK: - Branding

    private var brandingSection: some View {

        VStack(spacing: 12) {

            Image("CineTrackLogo")
                .resizable()
                .scaledToFit()
                .frame(width: 120, height: 120)
                .clipShape(
                    RoundedRectangle(cornerRadius: 26)
                )

            Text("CineTrack")
                .font(.largeTitle)
                .fontWeight(.heavy)
                .foregroundStyle(CineTrackTheme.green)

            Text("Discover. Watch. Track.")
                .font(.subheadline)
                .foregroundStyle(
                    CineTrackTheme.lightPurple
                )

            Text("Version \(appVersion)")
                .font(.caption)
                .foregroundStyle(
                    CineTrackTheme.textSecondary
                )
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
    }

    // MARK: - About the App

    private var aboutSection: some View {

        VStack(alignment: .leading, spacing: 12) {

            sectionTitle(
                "About the App",
                icon: "film.stack"
            )

            Text(
                "CineTrack is your personal movie companion. Discover new movies, explore different genres, build your watchlist, and keep track of everything you've watched."
            )
            .font(.subheadline)
            .foregroundStyle(
                CineTrackTheme.textSecondary
            )
            .lineSpacing(5)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background(CineTrackTheme.cardBackground)
        .clipShape(
            RoundedRectangle(cornerRadius: 16)
        )
    }

    // MARK: - Development

    private var developmentSection: some View {

        VStack(alignment: .leading, spacing: 14) {

            sectionTitle(
                "Development",
                icon: "chevron.left.forwardslash.chevron.right"
            )
            Text("G Cannon")
                .font(.title3)
                .fontWeight(.bold)
                .foregroundStyle(CineTrackTheme.green)

            Text("iOS Developer")
                .font(.subheadline)
                .foregroundStyle(CineTrackTheme.lightPurple)
            
            Text("San Francisco State University")
                .font(.headline)
                .foregroundStyle(.white)

            Text("CSC 680 — Final Project")
                .font(.subheadline)
                .foregroundStyle(
                    CineTrackTheme.textSecondary
                )

            Text("Fall 2026")
                .font(.caption)
                .foregroundStyle(
                    CineTrackTheme.textSecondary
                )

            Divider()

            Text("Built With")
                .font(.headline)
                .foregroundStyle(
                    CineTrackTheme.lightPurple
                )

            LazyVGrid(
                columns: [
                    GridItem(.flexible()),
                    GridItem(.flexible())
                ],
                spacing: 10
            ) {

                technologyBadge("SwiftUI")

                technologyBadge("SwiftData")

                technologyBadge("TMDB API")

                technologyBadge("MVVM")

                technologyBadge("URLSession")

                technologyBadge("Image Caching")
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background(CineTrackTheme.cardBackground)
        .clipShape(
            RoundedRectangle(cornerRadius: 16)
        )
    }

    // MARK: - TMDB Attribution

    private var attributionSection: some View {

        VStack(alignment: .leading, spacing: 16) {

            sectionTitle(
                "Data & Credits",
                icon: "info.circle"
            )

            Image("TMDBLogo")
                .resizable()
                .scaledToFit()
                .frame(width: 100, height: 40)
                .frame(maxWidth: .infinity)

            Text(
                "Movie information, ratings, posters, and recommendations are provided by The Movie Database."
            )
            .font(.subheadline)
            .foregroundStyle(
                CineTrackTheme.textSecondary
            )

            Text(
                "This product uses the TMDB API but is not endorsed or certified by TMDB."
            )
            .font(.caption)
            .foregroundStyle(
                CineTrackTheme.textSecondary
            )
            .lineSpacing(4)

            if let url = URL(
                string: "https://www.themoviedb.org"
            ) {

                Link(destination: url) {

                    Label(
                        "Visit TMDB",
                        systemImage: "arrow.up.right"
                    )
                    .fontWeight(.semibold)
                    .foregroundStyle(
                        CineTrackTheme.green
                    )
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(CineTrackTheme.background)
                    .clipShape(
                        RoundedRectangle(cornerRadius: 10)
                    )
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background(CineTrackTheme.cardBackground)
        .clipShape(
            RoundedRectangle(cornerRadius: 16)
        )
    }

    // MARK: - Reusable Components

    private func sectionTitle(
        _ title: String,
        icon: String
    ) -> some View {

        Label(title, systemImage: icon)
            .font(.title3)
            .fontWeight(.bold)
            .foregroundStyle(
                CineTrackTheme.lightPurple
            )
    }

    private func technologyBadge(
        _ title: String
    ) -> some View {

        Text(title)
            .font(.caption)
            .fontWeight(.semibold)
            .foregroundStyle(CineTrackTheme.green)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
            .background(CineTrackTheme.background)
            .clipShape(Capsule())
    }
}

#Preview {
    AboutView()
}
