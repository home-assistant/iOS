import Foundation

/// The folder the app and its Top Shelf extension share.
struct TVTopShelfFolder {
    let url: URL

    /// `nil` when the app is not signed with the app group.
    static var shared: TVTopShelfFolder? {
        guard let group = Bundle.main.object(forInfoDictionaryKey: "HAAppGroup") as? String else {
            return nil
        }
        // The caches are the one place tvOS lets an app write to in a shared container.
        return FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: group).map {
            TVTopShelfFolder(url: $0.appendingPathComponent("Library/Caches/TopShelf", isDirectory: true))
        }
    }

    private var contentsURL: URL {
        url.appendingPathComponent("contents.json")
    }

    func imageURL(_ name: String) -> URL {
        url.appendingPathComponent(name)
    }

    func read() -> TVTopShelfContents? {
        (try? Data(contentsOf: contentsURL)).flatMap { try? JSONDecoder().decode(TVTopShelfContents.self, from: $0) }
    }

    /// Writes the contents, and removes the images they no longer have.
    func write(_ contents: TVTopShelfContents) throws {
        try JSONEncoder().encode(contents).write(to: contentsURL, options: .atomic)
        let kept = Set(contents.items.map(\.image) + [contentsURL.lastPathComponent])
        for name in try FileManager.default.contentsOfDirectory(atPath: url.path) where !kept.contains(name) {
            try FileManager.default.removeItem(at: imageURL(name))
        }
    }

    func hasImage(_ name: String) -> Bool {
        FileManager.default.fileExists(atPath: imageURL(name).path)
    }

    func writeImage(_ data: Data, name: String) throws {
        try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        try data.write(to: imageURL(name), options: .atomic)
    }

    func remove() {
        try? FileManager.default.removeItem(at: url)
    }
}
