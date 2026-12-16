#if !os(watchOS)
import Alamofire
import Foundation

/// Presents a client certificate (mTLS) while the login's authorization code is exchanged for tokens:
/// the server is not saved yet at that point, so there is no `Server` to read the certificate from.
final class OnboardingClientCertificateDelegate: SessionDelegate, @unchecked Sendable {
    private let certificate: ClientCertificate

    init(certificate: ClientCertificate) {
        self.certificate = certificate
        super.init()
    }

    override func urlSession(
        _ session: URLSession,
        task: URLSessionTask,
        didReceive challenge: URLAuthenticationChallenge,
        completionHandler: @escaping (URLSession.AuthChallengeDisposition, URLCredential?) -> Void
    ) {
        if challenge.protectionSpace.authenticationMethod == NSURLAuthenticationMethodClientCertificate {
            do {
                let credential = try ClientCertificateManager.shared.urlCredential(for: certificate)
                HANetworkingEnvironment.current.log
                    .info("[mTLS] Using client certificate for token exchange: \(certificate.displayName)")
                completionHandler(.useCredential, credential)
                return
            } catch {
                HANetworkingEnvironment.current.log
                    .error("[mTLS] Failed to get credential for token exchange: \(error)")
            }
        }

        super.urlSession(session, task: task, didReceive: challenge, completionHandler: completionHandler)
    }
}
#endif
