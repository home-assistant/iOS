import Foundation
import Shared

/// Finds out whether an Apple TV could reach Home Assistant at an address: it has no client certificate to
/// show, which only some of a server's addresses may ask for.
struct AppleTVAddressCheck {
    enum Answer: Equatable {
        case found
        case clientCertificateRequired
        case notFound
    }

    /// The self-signed certificates the user accepted, for the servers of the app.
    var exceptions = SecurityExceptions()
    var configuration: URLSessionConfiguration = .ephemeral

    /// Asks for Home Assistant's manifest, which it serves to anyone.
    func ask(_ url: URL) async -> Answer {
        let delegate = SessionDelegate(exceptions: exceptions)
        let session = URLSession(configuration: configuration, delegate: delegate, delegateQueue: nil)
        defer { session.finishTasksAndInvalidate() }
        var request = URLRequest(url: url.appendingPathComponent("manifest.json"))
        request.timeoutInterval = 6
        request.cachePolicy = .reloadIgnoringLocalCacheData
        do {
            let (_, response) = try await session.data(for: request)
            // A server may ask for a certificate and do without one.
            if (response as? HTTPURLResponse)?.statusCode == 200 {
                return .found
            }
        } catch {
            Current.Log.info("An address for an Apple TV does not answer: \(error)")
            if let code = (error as? URLError)?.code, Self.certificateErrors.contains(code) {
                return .clientCertificateRequired
            }
        }
        return delegate.wasAskedForCertificate ? .clientCertificateRequired : .notFound
    }

    private static let certificateErrors: Set<URLError.Code> = [.clientCertificateRequired, .clientCertificateRejected]

    /// Goes on without a client certificate, as the Apple TV would, and remembers that one was asked for.
    final class SessionDelegate: NSObject, URLSessionDelegate {
        private let exceptions: SecurityExceptions
        private let lock = NSLock()
        private var isAsked = false

        var wasAskedForCertificate: Bool {
            lock.withLock { isAsked }
        }

        init(exceptions: SecurityExceptions) {
            self.exceptions = exceptions
        }

        func urlSession(
            _ session: URLSession,
            didReceive challenge: URLAuthenticationChallenge,
            completionHandler: @escaping (URLSession.AuthChallengeDisposition, URLCredential?) -> Void
        ) {
            if challenge.protectionSpace.authenticationMethod == NSURLAuthenticationMethodClientCertificate {
                lock.withLock { isAsked = true }
                completionHandler(.performDefaultHandling, nil)
                return
            }
            let (disposition, credential) = exceptions.evaluate(challenge)
            completionHandler(disposition, credential)
        }
    }
}
