import Foundation
import UIKit
import CryptoKit

@MainActor
final class ImageCache {

    static let shared = ImageCache()

    private let memoryCache = NSCache<NSURL, UIImage>()

    private let diskDirectory: URL

    private init() {

        memoryCache.countLimit = 100
        memoryCache.totalCostLimit = 50 * 1024 * 1024

        diskDirectory = FileManager.default.urls(
            for: .cachesDirectory,
            in: .userDomainMask
        )[0]
        .appendingPathComponent(
            "CineTrackImages",
            isDirectory: true
        )

        try? FileManager.default.createDirectory(
            at: diskDirectory,
            withIntermediateDirectories: true
        )
    }

    // MARK: - Retrieve Cached Image

    func image(for url: URL) -> UIImage? {

        // Check memory first

        if let image = memoryCache.object(
            forKey: url as NSURL
        ) {
            return image
        }

        // Check disk next

        let fileURL = cacheFileURL(for: url)

        guard let data = try? Data(contentsOf: fileURL),
              let image = UIImage(data: data)
        else {
            return nil
        }

        memoryCache.setObject(
            image,
            forKey: url as NSURL,
            cost: imageCost(image)
        )

        return image
    }

    // MARK: - Store Image

    func store(
        _ image: UIImage,
        data: Data,
        for url: URL
    ) {

        memoryCache.setObject(
            image,
            forKey: url as NSURL,
            cost: imageCost(image)
        )

        let fileURL = cacheFileURL(for: url)

        try? data.write(
            to: fileURL,
            options: .atomic
        )
    }

    // MARK: - Generate Cache Filename

    private func cacheFileURL(for url: URL) -> URL {

        let hash = SHA256.hash(
            data: Data(url.absoluteString.utf8)
        )

        let filename = hash.map {
            String(format: "%02x", $0)
        }.joined()

        return diskDirectory
            .appendingPathComponent(filename)
    }

    // MARK: - Memory Cost

    private func imageCost(_ image: UIImage) -> Int {

        guard let cgImage = image.cgImage else {
            return 0
        }

        return cgImage.bytesPerRow * cgImage.height
    }

    // MARK: - Clear Cache

    func clearCache() {

        memoryCache.removeAllObjects()

        try? FileManager.default.removeItem(
            at: diskDirectory
        )

        try? FileManager.default.createDirectory(
            at: diskDirectory,
            withIntermediateDirectories: true
        )
    }
}
