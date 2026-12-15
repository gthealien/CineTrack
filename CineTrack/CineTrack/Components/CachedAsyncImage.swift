import SwiftUI
import UIKit

struct CachedAsyncImage: View {

    let url: URL?

    @State private var image: UIImage?
    @State private var isLoading = true
    @State private var hasFailed = false
    @State private var retryCount = 0

    var body: some View {

        ZStack {

            CineTrackTheme.cardBackground

            if let image {

                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()

            } else if isLoading && url != nil {

                ProgressView()
                    .tint(CineTrackTheme.green)

            } else {

                placeholder
            }
        }
        .task(id: requestID) {

            await loadImage()
        }
    }

    // MARK: - Request Identifier

    private var requestID: String {

        "\(url?.absoluteString ?? "")-\(retryCount)"
    }

    // MARK: - Placeholder

    private var placeholder: some View {

        VStack(spacing: 8) {

            Image(systemName: "film")
                .font(.title2)
                .foregroundStyle(
                    CineTrackTheme.lightPurple
                )

            if hasFailed {

                Text("Image unavailable")
                    .font(.caption2)
                    .foregroundStyle(
                        CineTrackTheme.textSecondary
                    )
                    .multilineTextAlignment(.center)
            }
        }
        .padding(4)
    }

    // MARK: - Load Image

    @MainActor
    private func loadImage() async {

        guard !Task.isCancelled else {
            return
        }

        image = nil
        hasFailed = false
        isLoading = true

        guard let url else {

            isLoading = false
            return
        }

        // Check the cache before downloading

        if let cachedImage = ImageCache.shared.image(
            for: url
        ) {

            image = cachedImage
            isLoading = false

            return
        }

        // Download with automatic retries

        for attempt in 0..<3 {

            do {

                try Task.checkCancellation()

                let (data, response) =
                    try await URLSession.shared.data(
                        from: url
                    )

                try Task.checkCancellation()

                guard let httpResponse =
                        response as? HTTPURLResponse,
                      (200...299).contains(
                        httpResponse.statusCode
                      ),
                      let downloadedImage = UIImage(
                        data: data
                      )
                else {

                    throw URLError(.cannotDecodeContentData)
                }

                ImageCache.shared.store(
                    downloadedImage,
                    data: data,
                    for: url
                )

                image = downloadedImage
                isLoading = false

                return

            } catch {

                guard !Task.isCancelled else {
                    return
                }

                if attempt < 2 {

                    do {

                        try await Task.sleep(
                            nanoseconds: 1_000_000_000
                        )

                    } catch {

                        return
                    }

                } else {

                    print(
                        "Image loading failed: \(error)"
                    )
                }
            }
        }

        guard !Task.isCancelled else {
            return
        }

        hasFailed = true
        isLoading = false
    }
}
