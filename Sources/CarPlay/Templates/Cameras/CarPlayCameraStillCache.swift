#if !os(macOS)
import Foundation
import Shared
import UIKit

/// Keeps the last still of each camera on the phone, so the Cameras tab has something to show while the
/// new ones load.
///
/// Stills live in the caches folder, which isn't backed up, and those of a removed server are deleted.
final class CarPlayCameraStillCache {
    /// Cards are small, so there is no need to keep what a 4K camera sends.
    private static let maximumWidth: CGFloat = 640

    private let directory: URL
    private let queue = DispatchQueue(label: "carplay-camera-still-cache", qos: .utility)

    init(directory: URL = URL.cachesDirectory.appendingPathComponent("CarPlayCameraStills", isDirectory: true)) {
        self.directory = directory
    }

    func stills(for cameras: [CarPlayCamera]) -> [String: UIImage] {
        cameras.reduce(into: [:]) { result, camera in
            result[camera.entityId] = UIImage(contentsOfFile: url(for: camera).path)
        }
    }

    func store(_ image: UIImage, for camera: CarPlayCamera) {
        let url = url(for: camera)
        queue.async {
            do {
                try FileManager.default.createDirectory(
                    at: url.deletingLastPathComponent(),
                    withIntermediateDirectories: true
                )
                // CarPlay also runs while the phone is locked.
                try image.jpegData(compressionQuality: 0.7)?.write(
                    to: url,
                    options: [.atomic, .completeFileProtectionUntilFirstUserAuthentication]
                )
            } catch {
                Current.Log.error("CarPlay failed to cache a still of \(camera.entityId): \(error)")
            }
        }
    }

    func removeStills(exceptForServers serverIds: [String]) {
        // No servers at all more likely means that they aren't loaded yet.
        guard !serverIds.isEmpty else { return }
        let kept = Set(serverIds.map(Self.fileName))
        queue.async { [directory] in
            let folders = (try? FileManager.default.contentsOfDirectory(
                at: directory,
                includingPropertiesForKeys: nil
            )) ?? []
            for folder in folders where !kept.contains(folder.lastPathComponent) {
                try? FileManager.default.removeItem(at: folder)
            }
        }
    }

    static func scaledDown(_ image: UIImage) async -> UIImage {
        guard image.size.width > maximumWidth else { return image }
        let height = image.size.height * maximumWidth / image.size.width
        return await image.byPreparingThumbnail(ofSize: CGSize(width: maximumWidth, height: height)) ?? image
    }

    private func url(for camera: CarPlayCamera) -> URL {
        directory
            .appendingPathComponent(Self.fileName(camera.serverId), isDirectory: true)
            .appendingPathComponent(Self.fileName(camera.entityId) + ".jpg")
    }

    private static func fileName(_ identifier: String) -> String {
        identifier.addingPercentEncoding(withAllowedCharacters: .alphanumerics) ?? identifier
    }
}
#endif
