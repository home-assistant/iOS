import Foundation

/// Answers every request with "not connected", so the integrations' icons, which the repairs and
/// discovered devices pages read from Home Assistant's brands site, are never drawn in one run and
/// missing in the next.
final class OfflineURLProtocol: URLProtocol {
    /// Takes over the shared session's requests from here on, for the rest of the process.
    static let install: Void = {
        URLProtocol.registerClass(OfflineURLProtocol.self)
    }()

    /// A session that reaches nothing and keeps nothing, for the images that load through a
    /// session of their own rather than the shared one.
    static let session: URLSession = {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [OfflineURLProtocol.self]
        configuration.urlCache = nil
        return URLSession(configuration: configuration)
    }()

    override class func canInit(with request: URLRequest) -> Bool {
        true
    }

    override class func canonicalRequest(for request: URLRequest) -> URLRequest {
        request
    }

    override func startLoading() {
        client?.urlProtocol(self, didFailWithError: URLError(.notConnectedToInternet))
    }

    override func stopLoading() {}
}
