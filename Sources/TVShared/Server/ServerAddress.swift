import Foundation

/// Which of a server's addresses to use: the first one, in the order they came, that answers. At
/// home that is the local one, and the remote one when the local one is of no use from where the TV is.
public final class ServerAddress: @unchecked Sendable {
    public typealias Probe = @Sendable (URL) async -> Bool

    private let urls: [URL]
    private let probe: Probe
    private let grace: Duration
    private let lock = NSLock()
    private var active: URL?

    public init(urls: [URL], probe: @escaping Probe = ServerAddress.answers, grace: Duration = .seconds(1)) {
        self.urls = urls
        self.grace = grace
        self.probe = probe
        self.active = urls.first
    }

    public var current: URL? {
        lock.withLock { active }
    }

    /// Asks every address at once, and settles on the first in order that answers. Once one has, those
    /// before it are given a moment more and no longer: an address that is of no use from here may take
    /// long to say so. When none answers, the one there was stays, to be tried again.
    ///
    /// - Returns: whether one answered.
    @discardableResult
    public func resolve() async -> Bool {
        let probe = probe
        let grace = grace
        let found = await withTaskGroup(of: (index: Int, answers: Bool)?.self) { group -> Int? in
            for (index, url) in urls.enumerated() {
                group.addTask { await (index, probe(url)) }
            }
            var best: Int?
            var pending = Set(urls.indices)
            for await result in group {
                // The moment is over.
                guard let result else {
                    break
                }
                pending.remove(result.index)
                if result.answers {
                    if best == nil {
                        group.addTask {
                            try? await Task.sleep(for: grace)
                            return nil
                        }
                    }
                    best = min(best ?? result.index, result.index)
                }
                if let best, !pending.contains(where: { $0 < best }) {
                    break
                }
            }
            group.cancelAll()
            return best
        }
        guard let found else {
            return false
        }
        lock.withLock { active = urls[found] }
        return true
    }

    /// Whether a Home Assistant answers at an address: its manifest is served to anyone who asks.
    public static let answers = answers(over: .shared)

    /// The same, over a session that may have a client certificate to show.
    public static func answers(over session: URLSession) -> Probe {
        { url in await isHomeAssistant(at: url, session: session) }
    }

    private static func isHomeAssistant(at url: URL, session: URLSession) async -> Bool {
        var request = URLRequest(url: url.appendingPathComponent("manifest.json"))
        request.timeoutInterval = 6
        request.cachePolicy = .reloadIgnoringLocalCacheData
        guard let (_, response) = try? await session.data(for: request) else {
            return false
        }
        return (response as? HTTPURLResponse)?.statusCode == 200
    }
}
