import CryptoKit
import Foundation

/// A cache entry is scoped to one registration, login, server version and exact startup URL.
/// Only the digest is used on disk. Neither tokens nor cookies belong in the cache.
public struct LocalDashboardCache: Sendable, Equatable {
    private static let directory = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0]
        .appendingPathComponent("LocalDashboard-v1", isDirectory: true)
    // Serialize deletion with final writes, including writes prepared before logout.
    // Generation IDs never contain login credentials.
    private final class Registry: @unchecked Sendable {
        let lock = NSLock()
        var generations: [URL: UUID] = [:]
    }

    private static let registry = Registry()
    private let generation: UUID
    let folder: URL
    private let key: String
    public let url: URL
    public let allowsPreview: Bool
    public var allowsFrontend: Bool { url.scheme == "https" }

    private static func digest(_ value: String) -> String {
        SHA256.hash(data: Data(value.utf8)).map { String(format: "%02x", $0) }.joined()
    }

    public init?(
        serverID: String,
        login: String,
        version: String,
        url: URL,
        internalURL: URL? = nil,
        isOnHomeNetwork: Bool = false
    ) {
        guard !login.isEmpty, !serverID.isEmpty, url.host != nil, url.user == nil, url.password == nil,
              ["https", "http"].contains(url.scheme), url.fragment == nil,
              url.query == nil || url.query == "external_auth=1" else { return nil }
        let segments = url.pathComponents.dropFirst()
        let path = segments.first ?? ""
        guard segments.count <= 2,
              path.isEmpty || path == "lovelace" || path == "home" || Self.isDashboard(path, serverID: serverID),
              segments.allSatisfy({ !$0.contains("/") && !$0.contains("\\") && $0 != "." && $0 != ".." }),
              let encoded = URLComponents(url: url, resolvingAgainstBaseURL: false)?.percentEncodedPath,
              !encoded.lowercased().contains("%2f"), !encoded.contains("//") else { return nil }
        // The app may allow a fallback to HTTP even when the home network is unknown.
        // Never reuse executable content on that fallback, even if a file exists for the URL.
        self.allowsPreview = url.scheme == "https" || (
            isOnHomeNetwork && internalURL?.scheme == "http" &&
                internalURL?.host?.lowercased() == url.host?.lowercased() &&
                (internalURL?.port ?? 80) == (url.port ?? 80) &&
                internalURL?.user == nil && internalURL?.password == nil
        )
        self.url = url
        let directory = Self.directory.appendingPathComponent(Self.digest(serverID), isDirectory: true)
        self.folder = directory
        self.generation = Self.registry.lock.withLock {
            let id = Self.registry.generations[directory] ?? UUID()
            Self.registry.generations[directory] = id
            return id
        }
        self.key = Self.digest([login, version, url.absoluteString].joined(separator: "\u{0}"))
    }

    private static func isDashboard(_ path: String, serverID: String) -> Bool {
        guard let panels = try? AppPanel.panels(serverId: serverID) else { return false }
        return panels.contains {
            $0
                .path == path &&
                ($0.component == AppPanel.lovelaceComponent || $0.component == AppPanel.homeDashboardComponent)
        }
    }

    public static let enabled = Notification.Name("LocalDashboardCache.enabled")

    public static func clear() {
        registry.lock.withLock {
            registry.generations.removeAll()
            try? FileManager.default.removeItem(at: directory)
        }
        NotificationCenter.default.post(name: cleared, object: nil)
    }

    public static let cleared = Notification.Name("LocalDashboardCache.cleared")

    public func removeExpiredEntries() {
        let keys: Set<URLResourceKey> = [.contentModificationDateKey]
        guard let entries = try? FileManager.default.contentsOfDirectory(
            at: folder, includingPropertiesForKeys: Array(keys)
        ) else { return }
        for entry in entries {
            guard Self.registry.lock.withLock({ Self.registry.generations[folder] == generation }) else { return }
            let lifetime: TimeInterval = entry.pathExtension == "jpg" ? 86400 : 21600
            if let date = try? entry.resourceValues(forKeys: keys).contentModificationDate,
               -date.timeIntervalSinceNow > lifetime {
                Self.registry.lock.withLock {
                    guard Self.registry.generations[folder] == generation,
                          let current = try? entry.resourceValues(forKeys: keys).contentModificationDate,
                          current == date else { return }
                    try? FileManager.default.removeItem(at: entry)
                }
            }
        }
    }

    public var hasPage: Bool {
        page() != nil
    }

    public func removePage() {
        Self.registry.lock.withLock {
            guard Self.registry.generations[folder] == generation else { return }
            try? FileManager.default.removeItem(at: file(".plist"))
            try? FileManager.default.removeItem(at: file(".json"))
        }
    }

    public static func remove(serverID: String) {
        let folder = directory.appendingPathComponent(digest(serverID), isDirectory: true)
        registry.lock.withLock {
            registry.generations[folder] = nil
            try? FileManager.default.removeItem(at: folder)
        }
        NotificationCenter.default.post(name: cleared, object: serverID)
    }

    public func remove() {
        Self.registry.lock.withLock {
            guard Self.registry.generations[folder] == generation else { return }
            Self.registry.generations[folder] = nil
            try? FileManager.default.removeItem(at: folder)
        }
    }

    private func file(_ suffix: String) -> URL {
        folder.appendingPathComponent(key + suffix)
    }

    private func write(_ data: Data, suffix: String) throws {
        guard suffix == ".jpg" ? allowsPreview : allowsFrontend else { return }
        try Self.registry.lock.withLock {
            guard Self.registry.generations[folder] == generation else { return }
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            try data.write(to: file(suffix), options: [.atomic, .completeFileProtection])
        }
    }

    private func read(_ suffix: String, lifetime: TimeInterval) -> (Data, Date)? {
        let path = file(suffix)
        guard suffix == ".jpg" ? allowsPreview : allowsFrontend,
              let size = try? path.resourceValues(forKeys: [.fileSizeKey]).fileSize,
              size > 0, size <= (suffix == ".jpg" ? 8 : 2) * 1024 * 1024,
              let date = try? path.resourceValues(forKeys: [.contentModificationDateKey]).contentModificationDate,
              (0 ... lifetime).contains(-date.timeIntervalSinceNow),
              let data = try? Data(contentsOf: path),
              Self.registry.lock.withLock({ Self.registry.generations[folder] == generation }) else {
            return nil
        }
        return (data, date)
    }

    public func savePreview(_ data: Data) throws {
        guard !data.isEmpty, data.count <= 8 * 1024 * 1024 else { return }
        try write(data, suffix: ".jpg")
    }

    public func preview() -> (Data, Date)? {
        read(".jpg", lifetime: 86400)
    }

    private static func documentURL(_ url: URL) -> URL {
        guard url.path.isEmpty, var parts = URLComponents(url: url, resolvingAgainstBaseURL: false) else {
            return url
        }
        parts.path = "/"
        return parts.url ?? url
    }

    // WebKit handles all responses that require validation or request-specific variants.
    // Without an explicit lifetime, cap the public HA shell at six hours.
    private static func lifetime(_ response: HTTPURLResponse) -> TimeInterval? {
        func header(_ key: String) -> String {
            response.value(forHTTPHeaderField: key)?.lowercased() ?? ""
        }
        guard header("Set-Cookie").isEmpty, header("Expires").isEmpty,
              !header("Pragma").contains("no-cache"),
              header("Vary").split(separator: ",").allSatisfy({
                  $0.trimmingCharacters(in: .whitespaces) == "accept-encoding"
              }) else { return nil }
        var maximum: TimeInterval = 21600
        for part in header("Cache-Control").split(separator: ",") {
            let directive = part.trimmingCharacters(in: .whitespaces)
            if directive.hasPrefix("max-age=") {
                guard let seconds = UInt64(directive.dropFirst(8)) else { return nil }
                maximum = min(maximum, TimeInterval(seconds))
            } else if !["public", "private", "immutable", "must-revalidate", "no-transform"].contains(directive) {
                return nil
            }
        }
        let age = header("Age")
        guard let elapsed = UInt64(age.isEmpty ? "0" : age), TimeInterval(elapsed) < maximum else { return nil }
        return maximum - TimeInterval(elapsed)
    }

    private static func validDocument(_ data: Data, response: HTTPURLResponse) -> Bool {
        guard response.mimeType == "text/html", data.count < 1024 * 1024,
              let html = String(data: data, encoding: .utf8) else { return false }
        return html.contains("<home-assistant") && html.contains("/frontend_latest/")
    }

    public func savePage(_ data: Data, response: HTTPURLResponse) throws {
        // URLSession sends "/" for a host-only URL. Keep the query and all origin
        // components exact while accepting both spellings of the root.
        guard allowsFrontend else { return }
        guard let responseURL = response.url, Self.documentURL(responseURL) == Self.documentURL(url),
              response.statusCode == 200, Self.lifetime(response) != nil,
              Self.validDocument(data, response: response) else {
            removePage()
            return
        }
        var headers = [String: String]()
        for (name, value) in response.allHeaderFields {
            guard let name = name as? String, let value = value as? String,
                  !["content-encoding", "content-length", "transfer-encoding"].contains(name.lowercased()) else { continue }
            headers[name] = value
        }
        let archive: [String: Any] = ["headers": headers, "data": data]
        try write(
            PropertyListSerialization.data(fromPropertyList: archive, format: .binary, options: 0),
            suffix: ".plist"
        )
    }

    public func saveConfiguration(_ json: String) throws {
        guard allowsFrontend, json.utf8.count < 1024 * 1024,
              let value = try? JSONSerialization.jsonObject(with: Data(json.utf8)) as? [String: Any],
              let path = value["path"] as? String, !path.isEmpty,
              url.path.count <= 1 || url.pathComponents.dropFirst().first == path,
              let config = value["config"] as? [String: Any],
              config["views"] is [Any] || config["strategy"] is [String: Any] else { return }
        try write(Data(json.utf8), suffix: ".json")
    }

    /// The official frontend consumes llConfProm once, only for the matching llConfUrlPath.
    /// Never authorize interactive controls from disk. Reuse an existing frontend request
    /// when available. Resolve to the current config on change and propagate a denial.
    private func preload(_ data: Data) -> Data {
        guard let (config, _) = read(".json", lifetime: 21600),
              var html = String(data: data, encoding: .utf8),
              let head = html.range(of: "</head>", options: .caseInsensitive) else { return data }
        let script = """
        <script>
        (() => {
          const saved = JSON.parse(new TextDecoder().decode(
            Uint8Array.from(atob("\(config.base64EncodedString())"), c => c.charCodeAt(0))));
          if ("llConfProm" in window) return;
          let live, verified;
          window.llConfUrlPath = saved.path;
          Object.defineProperty(window, "llConfProm", {
            configurable: true,
            get() {
              if (window.llConfUrlPath !== saved.path || !window.hassConnection) return live;
              if (!verified) {
                const actual = live || window.hassConnection.then(({conn}) =>
                  conn.sendMessagePromise({type:"lovelace/config",url_path:saved.path === "lovelace" ? null : saved.path,force:false}));
                verified = Promise.resolve(actual).then(fresh =>
                  JSON.stringify(fresh) === JSON.stringify(saved.config) ? saved.config : fresh);
              }
              return verified;
            },
            set(value) {
              if (value !== undefined) { live = value; return; }
              delete window.llConfProm;
            }
          });
        })();
        </script>
        """
        html.insert(contentsOf: script, at: head.lowerBound)
        return Data(html.utf8)
    }

    public func page() -> (Data, HTTPURLResponse)? {
        guard allowsFrontend, let (bytes, date) = read(".plist", lifetime: 21600),
              let archive = try? PropertyListSerialization.propertyList(from: bytes, format: nil) as? [String: Any],
              let data = archive["data"] as? Data, let headers = archive["headers"] as? [String: String],
              let response = HTTPURLResponse(url: url, statusCode: 200, httpVersion: nil, headerFields: headers),
              Self.validDocument(data, response: response),
              let lifetime = Self.lifetime(response), -date.timeIntervalSinceNow < lifetime else { return nil }
        return (preload(data), response)
    }
}
