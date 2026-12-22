#if os(iOS)
import CryptoKit
import Foundation

/// A display-only summary from the frontend. Never deserialize cards or play back web content.
public struct OfflineDashboard: Codable, Equatable, Sendable {
    public struct Item: Codable, Equatable, Sendable {
        public enum Kind: String, Codable, Sendable {
            case mushroom, bubble, button, chip, heading, graph, unknown

            public init(from decoder: Decoder) throws {
                let value = try decoder.singleValueContainer().decode(String.self)
                self = Self(rawValue: value) ?? .unknown
            }
        }

        public enum Symbol: String, Codable, Sendable {
            case light, power, temperature, humidity, fan, meter, home, lamp, unknown

            public init(from decoder: Decoder) throws {
                let value = try decoder.singleValueContainer().decode(String.self)
                self = Self(rawValue: value) ?? .unknown
            }
        }

        public struct Layout: Codable, Equatable, Sendable {
            public let height: Int
            public let start: Int
            public let span: Int
            public let accent: Int?
            public let apex: Bool?
            public let icon: String?
            public let iconColor: Int?
            public let radius: Int?
            public let surface: Int?
            public let textColor: Int?
            public let ticks: [String]?
            public let times: [String]?

            // Match the frontend contrast check even for old or manually altered cache entries.
            private static func luminance(_ color: Int) -> Double {
                func component(_ shift: Int) -> Double {
                    let channel = Double((color >> shift) & 255) / 255
                    return channel <= 0.04045 ? channel / 12.92 : pow((channel + 0.055) / 1.055, 2.4)
                }
                return 0.2126 * component(16) + 0.7152 * component(8) + 0.0722 * component(0)
            }

            private var readable: Bool {
                guard let surface, let textColor else { return surface == nil && textColor == nil }
                guard (0 ... 0xFFFFFF).contains(surface), (0 ... 0xFFFFFF).contains(textColor) else { return false }
                let a = Self.luminance(surface)
                let b = Self.luminance(textColor)
                return (max(a, b) + 0.05) / (min(a, b) + 0.05) >= 4.5
            }

            fileprivate var valid: Bool {
                guard (28 ... 520).contains(height), (1 ... 12).contains(start),
                      (1 ... (13 - start)).contains(span), (0 ... 0xFFFFFF).contains(accent ?? 0) else { return false }
                guard readable, (0 ... 48).contains(radius ?? 12),
                      (0 ... 0xFFFFFF).contains(iconColor ?? 0) else { return false }
                if let icon {
                    guard (1 ... 48).contains(icon.utf8.count), icon.first != "-",
                          icon.utf8.allSatisfy({ (97 ... 122).contains($0) || (48 ... 57).contains($0) || $0 == 45 }) else { return false }
                }
                return [ticks, times].compactMap { $0 }.allSatisfy { labels in
                    labels.count <= 12 && labels.allSatisfy { (1 ... 32).contains($0.utf16.count) }
                }
            }
        }

        public var layout: Layout?
        public let name: String
        public let value: String
        public var kind: Kind?
        public var symbol: Symbol?
        public var active: Bool?
        /// Vertical coordinates in percent, sampled at equal horizontal intervals.
        public var trend: [Int]?
        /// Pairs of coordinates in thousandths of the plot width and height.
        public var curve: [Int]?

        fileprivate var validCurve: Bool {
            guard let curve else { return true }
            guard trend != nil, (4 ... 194).contains(curve.count), curve.count.isMultiple(of: 2),
                  curve[0] == 0, curve[curve.count - 2] == 1000 else { return false }
            return curve.indices.allSatisfy { i in
                (0 ... 1000).contains(curve[i]) && (i < 2 || !i.isMultiple(of: 2) || curve[i] >= curve[i - 2])
            }
        }
    }

    public let title: String
    public let path: String
    public let items: [Item]
    public var sections: Bool?

    public struct Entry: Codable, Equatable, Sendable {
        public let dashboard: OfflineDashboard
        public let savedAt: Date
        fileprivate let scope: String
        // Supplied only by WKWebView, never accepted from a web message.
        public fileprivate(set) var preview: Data? = nil
        #if DEBUG
        public static var example: Self {
            .init(dashboard: .init(title: "Home", path: "/home", items: [
                .init(name: "Kitchen", value: "59%", kind: .mushroom, symbol: .light, active: true),
                .init(name: "Desk", value: "Off", kind: .bubble, symbol: .power),
                .init(name: "Temperature", value: "21 °C", kind: .graph, trend: [20, 45, 37, 68, 34, 41]),
                .init(name: "Living room", value: "Off"),
                .init(name: "Hall", value: "18 °C"),
            ]), savedAt: Date(), scope: "")
        }
        #endif
        public var expiresAt: Date { savedAt.addingTimeInterval(86400) }
    }

    fileprivate func valid(hasPreview: Bool) -> Bool {
        func validText(_ string: String) -> Bool { (1 ... 160).contains(string.utf16.count) }
        return validText(title) && validText(path) && items.count <= 48 && (hasPreview || !items.isEmpty) &&
            items.allSatisfy { item in
                guard item.validCurve, item.layout?.valid != false, validText(item.name),
                      validText(item.value) || (item.kind != nil && item.value.isEmpty) else { return false }
                guard let trend = item.trend else { return true }
                return item.kind == .graph && (2 ... 32).contains(trend.count) && trend
                    .allSatisfy { (0 ... 100).contains($0) }
            }
    }

    public struct Store: Sendable, Equatable {
        public static let cleared = Notification.Name("OfflineDashboardCleared")
        private static let directory = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("OfflineDashboard-v1", isDirectory: true)
        private static let queue = DispatchQueue(label: "io.homeassistant.offline-dashboard", qos: .utility)
        private let file: URL
        private let scope: String
        private let path: String

        private static func digest(_ text: String) -> String {
            SHA256.hash(data: Data(text.utf8)).map { String(format: "%02x", $0) }.joined()
        }

        public init?(
            serverID: String,
            login: String,
            version: String,
            url: URL,
            trustedInternalURL: URL?,
            landscape: Bool = false
        ) {
            let trustedHTTP = url.scheme == "http" && trustedInternalURL?.scheme == "http" &&
                trustedInternalURL?.host?.lowercased() == url.host?.lowercased() &&
                (trustedInternalURL?.port ?? 80) == (url.port ?? 80)
            guard !serverID.isEmpty, !login.isEmpty, let host = url.host?.lowercased(),
                  url.user == nil, url.password == nil, url.fragment == nil,
                  url.query == nil || url.query == "external_auth=1",
                  url.scheme == "https" || trustedHTTP,
                  let encoded = URLComponents(url: url, resolvingAgainstBaseURL: false)?.percentEncodedPath,
                  encoded.isEmpty || encoded.range(
                      of: "^/([a-zA-Z0-9_-]+(/[a-zA-Z0-9_-]+)?/?)?$",
                      options: .regularExpression
                  ) != nil else { return nil }
            self.path = encoded.isEmpty ? "/" : encoded
            let base = Self.directory.appendingPathComponent(Self.digest(serverID))
            self.file = landscape ? base.appendingPathExtension("landscape") : base
            let port = url.port ?? (url.scheme == "https" ? 443 : 80)
            self.scope = Self
                .digest([serverID, login, version, url.scheme ?? "", host, String(port)].joined(separator: "\n"))
        }

        // Serialize writes and removals in submission order so a cache clear also drains pending saves.
        public static func clear(serverID: String? = nil) {
            let target = serverID.map { directory.appendingPathComponent(digest($0)) } ?? directory
            queue.async {
                try? FileManager.default.removeItem(at: target)
                if serverID != nil {
                    try? FileManager.default.removeItem(at: target.appendingPathExtension("landscape"))
                }
            }
            NotificationCenter.default.post(name: cleared, object: serverID)
        }

        // The image and accessible summary must always have the same age, account and route.
        private static let maximumImageBytes = 2_500_000

        public func save(_ payload: [String: Any], preview: Data? = nil, now: Date = Date()) {
            guard payload["path"] as? String == path, path != "/",
                  JSONSerialization.isValidJSONObject(payload),
                  let data = try? JSONSerialization.data(withJSONObject: payload), data.count <= 65536,
                  let dashboard = try? JSONDecoder().decode(OfflineDashboard.self, from: data) else { return }
            Self.queue.async {
                let image = preview.flatMap { (1 ... Self.maximumImageBytes).contains($0.count) ? $0 : nil }
                guard dashboard.valid(hasPreview: image != nil) else {
                    try? FileManager.default.removeItem(at: file)
                    return
                }
                let entry = OfflineDashboard.Entry(dashboard: dashboard, savedAt: now, scope: scope, preview: image)
                do {
                    try FileManager.default.createDirectory(at: Self.directory, withIntermediateDirectories: true)
                    try JSONEncoder().encode(entry).write(to: file, options: [.atomic, .completeFileProtection])
                } catch {
                    // Storage is optional. Do not retain an older summary after a failed update.
                    try? FileManager.default.removeItem(at: file)
                }
            }
        }

        public func read(now: Date = Date()) async -> OfflineDashboard.Entry? {
            await withCheckedContinuation { continuation in
                Self.queue.async {
                    guard let data = try? Data(contentsOf: file), data.count <= 3_410_000,
                          let entry = try? JSONDecoder().decode(OfflineDashboard.Entry.self, from: data),
                          entry.scope == scope, entry.savedAt <= now,
                          (entry.preview?.count ?? 0) <= Self.maximumImageBytes,
                          entry.dashboard.valid(hasPreview: entry.preview != nil),
                          path == "/" || entry.dashboard.path == path else {
                        continuation.resume(returning: nil)
                        return
                    }
                    guard now < entry.expiresAt else {
                        try? FileManager.default.removeItem(at: file)
                        continuation.resume(returning: nil)
                        return
                    }
                    continuation.resume(returning: entry)
                }
            }
        }
    }
}
#endif
