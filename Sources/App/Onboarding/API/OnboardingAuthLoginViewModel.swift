import Foundation
import PromiseKit
import Shared
import WebKit

/// The login web view of onboarding and re-authentication. The web view, its delegates and the
/// catching of the OAuth callback are `HAAuthKitUI`'s `HALoginViewModel`; this adds what is
/// the app's: the server's trust exceptions and client certificate, the frontend's user agent, and
/// the promises the auth flow observes.
final class OnboardingAuthLoginViewModel: HALoginViewModel {
    enum LoginError: Error {
        case invalidURL
    }

    let authDetails: OnboardingAuthDetails
    let promise: Promise<URL>

    /// The auth code extracted from the OAuth callback, together with `resolvedServerURL`.
    private(set) lazy var resultPromise: Promise<OnboardingAuthLoginResult> = promise
        .map { [weak self] url in
            if let code = url.queryItems?["code"] {
                return OnboardingAuthLoginResult(code: code, resolvedURL: self?.resolvedServerURL)
            } else {
                throw LoginError.invalidURL
            }
        }

    init(authDetails: OnboardingAuthDetails) {
        self.authDetails = authDetails
        let (promise, resolver) = Promise<URL>.pending()
        self.promise = promise

        super.init(request: authDetails.request, configuration: Self.configuration(for: authDetails))

        webView.isInspectable = true
        challengeHandler = { [authDetails] challenge in
            Self.answer(challenge, for: authDetails)
        }
        onOpenExternalURL = { url in
            openURLInBrowser(url, nil)
        }
        onCompletion = { result in
            switch result {
            case let .success(login):
                resolver.fulfill(login.callbackURL)
            case let .failure(error):
                // The auth flow tells a cancelled login from a failed one the PromiseKit way.
                resolver.reject(error is CancellationError ? PMKError.cancelled : error)
            }
        }
    }

    /// Either of the app's callback schemes ends the login, whichever build it was started from.
    override func isCallback(_ url: URL) -> Bool {
        url.scheme?.hasPrefix("homeassistant") == true
    }

    private static func configuration(for authDetails: OnboardingAuthDetails) -> WKWebViewConfiguration {
        // The server being onboarded isn't in `Current.servers` yet, so name its URL explicitly.
        // Settling this before the web view is built also keeps WebKit from recording the domain as
        // one that needed Enhanced Security, which the frontend would inherit afterwards.
        WebKitEnhancedSecurity.prepare(for: WebKitEnhancedSecurity.configuredFrontendURLs() + [authDetails.url])

        let configuration = WKWebViewConfiguration()
        configuration.applicationNameForUserAgent = HomeAssistantAPI.applicationNameForUserAgent
        configuration.defaultWebpagePreferences.preferredContentMode = Current.isCatalyst ? .desktop : .mobile
        return configuration
    }

    private static func answer(
        _ challenge: URLAuthenticationChallenge,
        for authDetails: OnboardingAuthDetails
    ) -> (URLSession.AuthChallengeDisposition, URLCredential?) {
        // Handle client certificate challenge (mTLS)
        if challenge.protectionSpace.authenticationMethod == NSURLAuthenticationMethodClientCertificate {
            let space = challenge.protectionSpace
            if let urls = authDetails.clientCertificateURLs,
               !URL.hostAndPortIdentities(of: urls).contains("\(space.host.lowercased()):\(space.port)") {
                return (.performDefaultHandling, nil)
            }
            return clientCertificateAnswer(for: authDetails)
        }

        // Handle server trust (including self-signed certs)
        return authDetails.exceptions.evaluate(challenge)
    }

    private static func clientCertificateAnswer(
        for authDetails: OnboardingAuthDetails
    ) -> (URLSession.AuthChallengeDisposition, URLCredential?) {
        guard let clientCertificate = authDetails.clientCertificate else {
            if authDetails.continuesWithoutClientCertificate {
                return (.performDefaultHandling, nil)
            }
            Current.Log.error("Client certificate required but none configured")
            return (.cancelAuthenticationChallenge, nil)
        }

        do {
            let credential = try ClientCertificateManager.shared.urlCredential(for: clientCertificate)
            Current.Log.info("Using client certificate: \(clientCertificate.displayName)")
            return (.useCredential, credential)
        } catch {
            Current.Log.error("Failed to get credential for client certificate: \(error)")
            return (.cancelAuthenticationChallenge, nil)
        }
    }
}

#if DEBUG
extension OnboardingAuthLoginViewModel {
    var webViewForTests: WKWebView {
        webView
    }
}
#endif
