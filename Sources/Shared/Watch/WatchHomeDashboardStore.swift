import Foundation

/// What the home dashboard of each server is made of (its areas, floors, devices, favorites), as a file
/// for each: the phone keeps it here to send to the watch, and the watch to draw the home from.
///
/// The watch can't read it from the server itself: it is only answered over the WebSocket, which watchOS
/// doesn't let apps open. The contents are opaque here, and written and read by the dashboards.
public enum WatchHomeDashboardStore {
    /// Posted on the main queue when the watch was sent other home dashboards than it had.
    public static let didChangeNotification = Notification.Name("WatchHomeDashboardStoreDidChange")

    private static let fileExtension = "json"
    /// Has one replacement finish before the next.
    private static let replacementLock = NSLock()

    /// Set only by tests, to keep their files apart.
    @TaskLocal static var directoryOverride: URL?

    private static var directory: URL {
        directoryOverride
            ?? AppConstants.AppGroupContainer.appendingPathComponent("WatchHomeDashboards", isDirectory: true)
    }

    private static func url(serverId: String) -> URL {
        let name = serverId.addingPercentEncoding(withAllowedCharacters: .alphanumerics) ?? serverId
        return directory.appendingPathComponent(name).appendingPathExtension(fileExtension)
    }

    public static func load(serverId: String) -> Data? {
        try? Data(contentsOf: url(serverId: serverId))
    }

    /// The servers there is something for.
    public static var serverIds: Set<String> {
        let files = (try? FileManager.default.contentsOfDirectory(at: directory, includingPropertiesForKeys: nil)) ?? []
        return Set(files.filter { $0.pathExtension == fileExtension }.map { file in
            let name = file.deletingPathExtension().lastPathComponent
            return name.removingPercentEncoding ?? name
        })
    }

    /// Everything there is, by server.
    public static func loadAll() -> [String: Data] {
        serverIds.reduce(into: [:]) { $0[$1] = load(serverId: $1) }
    }

    /// Keeps the contents for a server.
    ///
    /// - Returns: whether they are any different from what there was.
    @discardableResult
    public static func save(_ data: Data, serverId: String) throws -> Bool {
        guard load(serverId: serverId) != data else { return false }
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        // Read while the phone or the watch is locked too.
        try data.write(
            to: url(serverId: serverId),
            options: [.atomic, .completeFileProtectionUntilFirstUserAuthentication]
        )
        return true
    }

    /// Forgets the servers other than these.
    public static func removeAll(except keptServerIds: [String]) {
        for serverId in serverIds.subtracting(keptServerIds) {
            try? FileManager.default.removeItem(at: url(serverId: serverId))
        }
    }

    /// Replaces everything there is, and announces it when it is any different.
    ///
    /// - Returns: whether it is.
    @discardableResult
    public static func replaceAll(with contents: [String: Data]) throws -> Bool {
        replacementLock.lock()
        defer { replacementLock.unlock() }
        guard loadAll() != contents else { return false }
        // Whatever could be replaced before a failure has changed too.
        defer {
            DispatchQueue.main.async {
                NotificationCenter.default.post(name: didChangeNotification, object: nil)
            }
        }
        for serverId in serverIds.subtracting(contents.keys) {
            try FileManager.default.removeItem(at: url(serverId: serverId))
        }
        for (serverId, data) in contents {
            try save(data, serverId: serverId)
        }
        return true
    }
}
