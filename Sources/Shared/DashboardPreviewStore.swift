#if os(iOS)
import CryptoKit
import Foundation
import os
import UIKit

/// A display-only picture, never a document to load into the authenticated web view.
public struct DashboardPreviewStore: Equatable, Sendable {
    public struct Preview: Sendable {
        public let image: UIImage
        public let savedAt: Date
        public let windowSize: CGSize
        fileprivate var source: (scope: String, route: String, slot: String, generation: UUID)?

        public init(image: UIImage, savedAt: Date, windowSize: CGSize) {
            self.image = image
            self.savedAt = savedAt
            self.windowSize = windowSize
        }

        public var expiresAt: Date { savedAt.addingTimeInterval(lifetime) }

        public func matches(_ window: CGSize) -> Bool {
            guard image.size.width > 0, image.size.height > 0,
                  abs(windowSize.width - window.width) < 1,
                  abs(windowSize.height - window.height) < 1 else { return false }
            // WebKit can start below a themed status bar or iPad window controls.
            // Keep the bottom fixed. Do not stretch a smaller page across the window.
            let height = window.width * image.size.height / image.size.width
            if height > window.height {
                // In a narrow window a fraction of a pixel in width can mean several points
                // in projected height. Check the actual side gap when scaled to fit.
                let width = window.height * image.size.width / image.size.height
                return window.width - width < 1
            }
            return window.height - height <= 80
        }
    }

    private struct Record: Codable {
        let savedAt: Date
        let scope: String
        let route: String
        let jpeg: Data
    }

    public static let cleared = Notification.Name("DashboardPreviewCleared")
    private static let queue = DispatchQueue(label: "io.homeassistant.dashboard-preview", qos: .userInitiated)
    private static let generations = OSAllocatedUnfairLock(initialState: [String: UUID]())
    private static let lifetime: TimeInterval = 24 * 60 * 60
    private static let maximumImageBytes = 2_500_000
    private static let root: URL = {
        let caches = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0]
        // The prototype stored card values and images without their window size. Never replay those.
        try? FileManager.default.removeItem(at: caches.appendingPathComponent("OfflineDashboard-v1"))
        return caches.appendingPathComponent("DashboardPreviews", isDirectory: true)
    }()

    private let server: String
    private let generation: UUID
    private let scope: String
    private let route: String?
    private let windowSize: CGSize
    private let slot: String

    private var directory: URL { Self.root.appendingPathComponent(server, isDirectory: true) }
    var file: URL { directory.appendingPathComponent(slot) }
    private var isCurrent: Bool { Self.generations.withLock { $0[server] == generation } }

    private static func digest(_ text: String) -> String {
        SHA256.hash(data: Data(text.utf8)).map { String(format: "%02x", $0) }.joined()
    }

    public init?(
        serverID: String,
        login: String,
        version: String,
        url: URL,
        trustedInternalURL: URL?,
        windowSize: CGSize,
        safeArea: UIEdgeInsets = .zero
    ) {
        let trustedHTTP = url.scheme == "http" && trustedInternalURL?.baseIsEqual(to: url) == true
        guard !serverID.isEmpty, !login.isEmpty, let host = url.host?.lowercased(), !host.isEmpty,
              url.user == nil, url.password == nil, url.fragment == nil,
              url.query == nil || url.query == "external_auth=1",
              url.scheme == "https" || trustedHTTP,
              let path = URLComponents(url: url, resolvingAgainstBaseURL: false)?.percentEncodedPath,
              path.isEmpty || path
              .range(of: "^/([a-zA-Z0-9_-]+(/[a-zA-Z0-9_-]+)?/?)?$", options: .regularExpression) != nil,
              windowSize.width.isFinite, windowSize.height.isFinite,
              windowSize.width >= 1, windowSize.height >= 1 else { return nil }

        let server = Self.digest(serverID)
        self.server = server
        self.generation = Self.generations.withLock { generations in
            if let existing = generations[server] { return existing }
            let generation = UUID()
            generations[server] = generation
            return generation
        }
        let port = url.port ?? (url.scheme == "https" ? 443 : 80)
        self.scope = Self.digest([server, login, version, url.scheme ?? "", host, String(port)].joined(separator: "\n"))
        // A root request can show the last dashboard. Explicit destinations must match its path.
        self.route = path.isEmpty || path == "/" ? nil : Self.digest(path)
        self.windowSize = windowSize
        // Use points, not JPEG pixels. Even windows with identical proportions can have different grids.
        self.slot = Self.digest(
            [
                windowSize.width,
                windowSize.height,
                safeArea.top,
                safeArea.left,
                safeArea.right,
                safeArea.bottom,
            ]
            .map { String(describing: $0.rounded()) }.joined(separator: "/")
        )
    }

    /// The app can open the server root before the frontend resolves its default view.
    /// Keep a picture across that redirect only if it is the resolved destination.
    public func contains(_ preview: Preview) -> Bool {
        guard let source = preview.source, isCurrent else { return false }
        return source.scope == scope && source.generation == generation && source.slot == slot &&
            (route == nil || route == source.route) && preview.matches(windowSize)
    }

    public static func clear(serverID: String? = nil) {
        let key = serverID.map(digest)
        // Invalidate snapshots that are still inside WebKit, including those from another window.
        generations.withLock { generations in
            if let key { generations[key] = nil } else { generations.removeAll() }
        }
        queue.async {
            let target = key.map { root.appendingPathComponent($0) } ?? root
            try? FileManager.default.removeItem(at: target)
        }
        NotificationCenter.default.post(name: cleared, object: serverID)
    }

    public func save(_ jpeg: Data, now: Date = Date()) {
        guard let route else { return }
        Self.queue.async {
            guard isCurrent else { return }
            // Two windows can finish encoding out of order. An earlier capture must not
            // replace a more recent one, even when the earlier encode failed.
            if let latest = record(), latest.scope == scope, latest.savedAt > now, latest.savedAt <= Date() {
                return
            }
            guard (1 ... Self.maximumImageBytes).contains(jpeg.count),
                  now.timeIntervalSinceReferenceDate.isFinite else {
                try? FileManager.default.removeItem(at: file)
                return
            }
            do {
                try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
                let record = Record(savedAt: now, scope: scope, route: route, jpeg: jpeg)
                let data = try PropertyListEncoder().encode(record)
                try data.write(to: file, options: [.atomic, .completeFileProtection])
                try prune()
            } catch {
                // Storage is optional. Do not retain an older picture after a failed update.
                try? FileManager.default.removeItem(at: file)
            }
        }
    }

    // One picture per window size, with a hard limit even during continuous iPad resizing.
    private func prune() throws {
        let files = try FileManager.default.contentsOfDirectory(
            at: directory,
            includingPropertiesForKeys: [.contentModificationDateKey]
        )
        let others = files.filter { $0.lastPathComponent != slot }.map { url in
            (
                url,
                (try? url.resourceValues(forKeys: [.contentModificationDateKey]).contentModificationDate) ??
                    .distantPast
            )
        }
        for (index, item) in others.sorted(by: { $0.1 > $1.1 }).enumerated()
            where index >= 3 || item.1.timeIntervalSinceNow <= -Self.lifetime {
            try? FileManager.default.removeItem(at: item.0)
        }
    }

    public func read(now: Date = Date()) async -> Preview? {
        await withCheckedContinuation { continuation in
            Self.queue.async {
                continuation.resume(returning: load(now: now))
            }
        }
    }

    private func record() -> Record? {
        guard let size = try? file.resourceValues(forKeys: [.fileSizeKey]).fileSize,
              size <= Self.maximumImageBytes + 1024, let data = try? Data(contentsOf: file) else { return nil }
        return try? PropertyListDecoder().decode(Record.self, from: data)
    }

    private func load(now: Date) -> Preview? {
        guard isCurrent, let record = record(), record.scope == scope,
              route == nil || route == record.route else { return nil }
        guard record.savedAt <= now, now.timeIntervalSince(record.savedAt) < Self.lifetime,
              record.jpeg.count <= Self.maximumImageBytes,
              let image = UIImage(data: record.jpeg), max(image.size.width, image.size.height) <= 4096,
              let decoded = image.preparingForDisplay() else {
            try? FileManager.default.removeItem(at: file)
            return nil
        }
        guard isCurrent else { return nil }
        var preview = Preview(image: decoded, savedAt: record.savedAt, windowSize: windowSize)
        preview.source = (record.scope, record.route, slot, generation)
        return preview
    }
}
#endif
