import Foundation
import UIKit

/// Static utility for JPEG thumbnail I/O in `Documents/thumbnails/`.
enum ThumbnailStore {

    private static var thumbnailsDirectory: URL {
        URL.documentsDirectory.appending(path: "thumbnails")
    }

    /// Saves a thumbnail image as JPEG for the given tab ID.
    /// Returns the filename on success, or `nil` on failure.
    static func save(_ image: UIImage, for tabID: UUID) -> String? {
        let directory = thumbnailsDirectory
        do {
            try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        } catch {
            return nil
        }

        let filename = "\(tabID.uuidString).jpg"
        let fileURL = directory.appending(path: filename)

        guard let data = image.jpegData(compressionQuality: 0.7) else { return nil }

        do {
            try data.write(to: fileURL, options: .atomic)
            return filename
        } catch {
            return nil
        }
    }

    /// Loads a thumbnail image from the given filename.
    static func load(filename: String) -> UIImage? {
        let fileURL = thumbnailsDirectory.appending(path: filename)
        guard let data = try? Data(contentsOf: fileURL) else { return nil }
        return UIImage(data: data)
    }

    /// Deletes the thumbnail file for the given tab ID.
    static func delete(for tabID: UUID) {
        let filename = "\(tabID.uuidString).jpg"
        let fileURL = thumbnailsDirectory.appending(path: filename)
        try? FileManager.default.removeItem(at: fileURL)
    }

    /// Removes thumbnail files whose tab IDs are not in the `keeping` set.
    static func pruneOrphans(keeping validIDs: Set<UUID>) {
        let directory = thumbnailsDirectory
        guard let contents = try? FileManager.default.contentsOfDirectory(
            at: directory,
            includingPropertiesForKeys: nil
        ) else { return }

        for fileURL in contents {
            let name = fileURL.deletingPathExtension().lastPathComponent
            guard let fileID = UUID(uuidString: name) else {
                try? FileManager.default.removeItem(at: fileURL)
                continue
            }
            if !validIDs.contains(fileID) {
                try? FileManager.default.removeItem(at: fileURL)
            }
        }
    }
}
