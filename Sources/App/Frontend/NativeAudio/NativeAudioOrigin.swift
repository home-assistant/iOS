import Foundation

struct NativeAudioOrigin: Hashable {
    let url: URL

    var value: String { url.absoluteString }

    init?(scheme: String, host: String, port: Int?) {
        let scheme = scheme.lowercased()
        guard ["http", "https"].contains(scheme), !host.isEmpty else { return nil }
        var components = URLComponents()
        components.scheme = scheme
        components.host = host.lowercased()
        let defaultPort = scheme == "https" ? 443 : 80
        if let port, port != 0, port != defaultPort {
            components.port = port
        }
        guard let url = components.url else { return nil }
        self.url = url
    }

    init?(url: URL) {
        guard let scheme = url.scheme, let host = url.host else { return nil }
        self.init(scheme: scheme, host: host, port: url.port)
    }
}
