import Foundation
import HAAuthKit

/// How the TV talks HTTP to one server: with the client certificate it was given for it, if any.
///
/// The certificate is shown to the server's own addresses and to nobody else, wherever a request is
/// redirected to.
public final class ServerHTTP: Sendable {
    public let certificate: HAClientCertificate?
    /// Sends what is asked of the server.
    public let urlSession: URLSession
    /// Sends the requests about the TV's tokens.
    public let transport: HAAuthTransport
    private let answers: Answers

    /// - Parameters:
    ///   - urls: the server's addresses.
    ///   - configuration: of the sessions that have a certificate to show.
    public init(urls: [URL], certificate: HAClientCertificate?, configuration: URLSessionConfiguration = .ephemeral) {
        let answers = Answers(urls: urls, certificate: certificate)
        self.certificate = certificate
        self.answers = answers
        self.urlSession = certificate == nil
            ? .shared
            : URLSession(configuration: configuration, delegate: answers, delegateQueue: nil)
        self.transport = certificate == nil
            ? HAURLSessionAuthTransport()
            : HAURLSessionAuthTransport(
                configuration: configuration,
                challengeHandler: { answers.answer(to: $0) }
            )
    }

    deinit {
        if certificate != nil {
            urlSession.finishTasksAndInvalidate()
        }
    }

    /// The answer to a server that wants to know who is asking.
    public func answer(
        to challenge: URLAuthenticationChallenge
    ) -> (URLSession.AuthChallengeDisposition, URLCredential?) {
        answers.answer(to: challenge)
    }

    private final class Answers: NSObject, URLSessionDelegate, Sendable {
        private let security: HAConnectionSecurity
        private let hosts: Set<String>

        init(urls: [URL], certificate: HAClientCertificate?) {
            self.security = HAConnectionSecurity(clientCertificate: certificate)
            self.hosts = Set(urls.compactMap { url in
                url.host.map { Self.host($0, port: url.port ?? (url.scheme?.lowercased() == "https" ? 443 : 80)) }
            })
        }

        private static func host(_ name: String, port: Int) -> String {
            "\(name.lowercased()):\(port)"
        }

        func answer(
            to challenge: URLAuthenticationChallenge
        ) -> (URLSession.AuthChallengeDisposition, URLCredential?) {
            let space = challenge.protectionSpace
            guard hosts.contains(Self.host(space.host, port: space.port)) else {
                return (.performDefaultHandling, nil)
            }
            return security.answer(to: challenge)
        }

        func urlSession(
            _ session: URLSession,
            didReceive challenge: URLAuthenticationChallenge
        ) async -> (URLSession.AuthChallengeDisposition, URLCredential?) {
            answer(to: challenge)
        }
    }
}
