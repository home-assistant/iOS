import Foundation

public enum WatchHomeStatesCache {
    private static let fileExtension = "json"

    private static let cachesDirectory = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0]
        .appendingPathComponent("WatchHomeStates", isDirectory: true)

    @TaskLocal static var directoryOverride: URL?

    private static var directory: URL {
        directoryOverride ?? cachesDirectory
    }

    private static func url(serverId: String) -> URL {
        let name = serverId.addingPercentEncoding(withAllowedCharacters: .alphanumerics) ?? serverId
        return directory.appendingPathComponent(name).appendingPathExtension(fileExtension)
    }

    public static func load(serverId: String) -> Data? {
        try? Data(contentsOf: url(serverId: serverId))
    }

    public static var serverIds: Set<String> {
        let files = (try? FileManager.default.contentsOfDirectory(at: directory, includingPropertiesForKeys: nil)) ?? []
        return Set(files.filter { $0.pathExtension == fileExtension }.map { file in
            let name = file.deletingPathExtension().lastPathComponent
            return name.removingPercentEncoding ?? name
        })
    }

    public static func save(_ states: Data, serverId: String) throws {
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        try states.write(
            to: url(serverId: serverId),
            options: [.atomic, .completeFileProtectionUntilFirstUserAuthentication]
        )
    }

    public static func removeAll(except keptServerIds: [String]) {
        for serverId in serverIds.subtracting(keptServerIds) {
            try? FileManager.default.removeItem(at: url(serverId: serverId))
        }
    }
}
