import Foundation
import UIKit

// MARK: - ImageStore

/// File-system–backed cover art manager.
///
/// Keeps raw image data OUT of MovieEdition (and therefore out of the
/// persistence payload). Instead, MovieEdition holds a filename string,
/// and ImageStore reads/writes actual image files from the App Support
/// directory's "CoverArt" subfolder.
///
/// Usage pattern:
///   1. Call `saveImage(_:forEditionID:)` → returns a filename string
///   2. Store that filename in `MovieEdition.localCoverImageFilename`
///   3. Call `loadImage(filename:)` when the view needs it
///   4. Call `deleteImage(forEditionID:)` when an edition is removed
final class ImageStore {

    // MARK: - Directory

    private let coverArtDirectory: URL = {
        let urls = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)
        let dir = urls[0]
            .appendingPathComponent("CollectorsVault", isDirectory: true)
            .appendingPathComponent("CoverArt", isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir
    }()

    private func fileURL(for filename: String) -> URL {
        coverArtDirectory.appendingPathComponent(filename)
    }

    // MARK: - In-Memory Cache

    private var cache: NSCache<NSString, UIImage> = {
        let c = NSCache<NSString, UIImage>()
        c.countLimit = 100
        c.totalCostLimit = 50 * 1024 * 1024  // 50 MB
        return c
    }()

    // MARK: - Save

    /// Saves a UIImage as JPEG and returns the filename.
    /// Pass the returned filename to `MovieEdition.localCoverImageFilename`.
    @discardableResult
    func saveImage(_ image: UIImage, forEditionID id: UUID) -> String? {
        let filename = "\(id.uuidString).jpg"
        let url = fileURL(for: filename)

        guard let data = image.jpegData(compressionQuality: 0.85) else { return nil }

        do {
            try data.write(to: url, options: [.atomic])
            cache.setObject(image, forKey: filename as NSString)
            return filename
        } catch {
            return nil
        }
    }

    /// Saves raw Data (e.g. from PhotosPicker) as JPEG.
    @discardableResult
    func saveImageData(_ data: Data, forEditionID id: UUID) -> String? {
        guard let image = UIImage(data: data) else { return nil }
        return saveImage(image, forEditionID: id)
    }

    // MARK: - Load

    /// Returns the cached or disk-loaded image for a filename.
    /// Returns nil if the file does not exist.
    func loadImage(filename: String) -> UIImage? {
        if let cached = cache.object(forKey: filename as NSString) {
            return cached
        }
        let url = fileURL(for: filename)
        guard FileManager.default.fileExists(atPath: url.path),
              let image = UIImage(contentsOfFile: url.path) else { return nil }
        cache.setObject(image, forKey: filename as NSString)
        return image
    }

    /// Convenience: load directly from an edition's filename.
    func loadImage(forEdition edition: MovieEdition) -> UIImage? {
        guard let filename = edition.localCoverImageFilename else { return nil }
        return loadImage(filename: filename)
    }

    // MARK: - Delete

    func deleteImage(filename: String) {
        cache.removeObject(forKey: filename as NSString)
        let url = fileURL(for: filename)
        try? FileManager.default.removeItem(at: url)
    }

    func deleteImage(forEditionID id: UUID) {
        let filename = "\(id.uuidString).jpg"
        deleteImage(filename: filename)
    }

    // MARK: - Purge Orphans

    /// Removes image files that are not referenced by any live edition.
    /// Safe to call on a background task.
    func purgeOrphans(liveFilenames: Set<String>) {
        guard let contents = try? FileManager.default.contentsOfDirectory(
            at: coverArtDirectory,
            includingPropertiesForKeys: nil
        ) else { return }

        for url in contents {
            let filename = url.lastPathComponent
            if !liveFilenames.contains(filename) {
                try? FileManager.default.removeItem(at: url)
                cache.removeObject(forKey: filename as NSString)
            }
        }
    }

    // MARK: - Stats

    var totalDiskSize: Int? {
        guard let contents = try? FileManager.default.contentsOfDirectory(
            at: coverArtDirectory,
            includingPropertiesForKeys: [.fileSizeKey]
        ) else { return nil }

        return contents.compactMap { url in
            (try? url.resourceValues(forKeys: [.fileSizeKey]))?.fileSize
        }.reduce(0, +)
    }
}
