import Foundation
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import Testing
import WebKit

/// The login web view's loading state and the authentication challenges it answers: a client
/// certificate it doesn't have, one the keychain can't provide, and everything else handed to the
/// server's security exceptions.
///
/// Shared state: creating the view model runs `WebKitEnhancedSecurity.prepare`, which writes or removes
/// its override in `UserDefaults.standard`, the same key `WebKitEnhancedSecurityTests` sets and asserts.
@Suite(.sharedState)
@MainActor
struct OnboardingAuthLoginViewModelChallengeTests {
    private final class ChallengeSender: NSObject, URLAuthenticationChallengeSender {
        func use(_ credential: URLCredential, for challenge: URLAuthenticationChallenge) {}
        func continueWithoutCredential(for challenge: URLAuthenticationChallenge) {}
        func cancel(_ challenge: URLAuthenticationChallenge) {}
    }

    private func makeViewModel() throws -> OnboardingAuthLoginViewModel {
        try OnboardingAuthLoginViewModel(authDetails: OnboardingAuthDetails(
            baseURL: #require(URL(string: "http://127.0.0.1:9"))
        ))
    }

    private func challenge(method: String) -> URLAuthenticationChallenge {
        URLAuthenticationChallenge(
            protectionSpace: URLProtectionSpace(
                host: "127.0.0.1",
                port: 9,
                protocol: NSURLProtectionSpaceHTTPS,
                realm: nil,
                authenticationMethod: method
            ),
            proposedCredential: nil,
            previousFailureCount: 0,
            failureResponse: nil,
            error: nil,
            sender: ChallengeSender()
        )
    }

    private func answer(
        _ challenge: URLAuthenticationChallenge,
        on viewModel: OnboardingAuthLoginViewModel
    ) -> URLSession.AuthChallengeDisposition? {
        var disposition: URLSession.AuthChallengeDisposition?
        viewModel.webView(viewModel.webView, didReceive: challenge) { result, _ in
            disposition = result
        }
        return disposition
    }

    @Test func aClientCertificateChallengeWithoutACertificateIsCancelled() throws {
        let viewModel = try makeViewModel()
        #expect(
            answer(challenge(method: NSURLAuthenticationMethodClientCertificate), on: viewModel)
                == .cancelAuthenticationChallenge
        )
    }

    /// A page may bring in another site, which can ask as well.
    @Test func aClientCertificateIsNotShownToAnotherHost() throws {
        let viewModel = try makeViewModel()
        viewModel.authDetails.clientCertificate = ClientCertificate(keychainIdentifier: "id", displayName: "Mine")
        viewModel.authDetails.clientCertificateURLs = try [#require(URL(string: "https://home.example.com"))]
        let challenge = challenge(method: NSURLAuthenticationMethodClientCertificate)
        #expect(answer(challenge, on: viewModel) == .performDefaultHandling)
        // The one that asks: it is not in the keychain, which is as far as this goes.
        viewModel.authDetails.clientCertificateURLs = try [#require(URL(string: "https://127.0.0.1:9"))]
        #expect(answer(challenge, on: viewModel) == .cancelAuthenticationChallenge)
    }

    /// For a server that asks for a certificate and does without one.
    @Test func aClientCertificateChallengeCanBeGoneOnFromWithoutACertificate() throws {
        let viewModel = try makeViewModel()
        viewModel.authDetails.continuesWithoutClientCertificate = true
        #expect(
            answer(challenge(method: NSURLAuthenticationMethodClientCertificate), on: viewModel)
                == .performDefaultHandling
        )
    }

    @Test func aClientCertificateMissingFromTheKeychainIsCancelled() throws {
        let viewModel = try makeViewModel()
        viewModel.authDetails.clientCertificate = ClientCertificate(
            keychainIdentifier: "missing-\(UUID().uuidString)",
            displayName: "Missing"
        )
        #expect(
            answer(challenge(method: NSURLAuthenticationMethodClientCertificate), on: viewModel)
                == .cancelAuthenticationChallenge
        )
    }

    @Test func otherChallengesAreLeftToTheSecurityExceptions() throws {
        let viewModel = try makeViewModel()
        #expect(answer(challenge(method: NSURLAuthenticationMethodHTTPBasic), on: viewModel) != nil)
    }

    @Test func theLoadingStateFollowsNavigation() throws {
        let viewModel = try makeViewModel()

        viewModel.webView(viewModel.webView, didStartProvisionalNavigation: nil)
        #expect(viewModel.isLoading)
        viewModel.webView(viewModel.webView, didFinish: nil)
        #expect(!viewModel.isLoading)

        viewModel.webView(viewModel.webView, didStartProvisionalNavigation: nil)
        viewModel.webView(viewModel.webView, didFailProvisionalNavigation: nil, withError: URLError(.timedOut))
        #expect(!viewModel.isLoading)
    }

    @Test func aClientCertificateFromTheKeychainIsUsed() throws {
        let viewModel = try makeViewModel()
        let certificate = try ClientCertificateManager.shared.importP12(
            data: ClientCertificateFixture.data,
            password: ClientCertificateFixture.password,
            identifier: UUID().uuidString
        )
        defer { try? ClientCertificateManager.shared.delete(certificate: certificate) }
        viewModel.authDetails.clientCertificate = certificate

        #expect(
            answer(challenge(method: NSURLAuthenticationMethodClientCertificate), on: viewModel)
                == .useCredential
        )
    }

    // MARK: - Links that open a new window

    @Test func aLinkThatOpensANewWindowGoesToTheBrowser() throws {
        let previousOpener = URLOpener.shared
        let opener = MockURLOpener()
        URLOpener.shared = opener
        defer { URLOpener.shared = previousOpener }
        let viewModel = try makeViewModel()
        let url = try #require(URL(string: "https://www.home-assistant.io/docs/authentication/"))

        var requestWithoutURL = URLRequest(url: url)
        requestWithoutURL.url = nil
        // WebKit objects made outside WebKit must never be released (see `StubNavigationResponse`).
        let features = WKWindowFeatures()
        _ = Unmanaged.passRetained(features)

        let created = viewModel.webView(
            viewModel.webView,
            createWebViewWith: WKWebViewConfiguration(),
            for: StubNewWindowNavigationAction(request: URLRequest(url: url)),
            windowFeatures: features
        )
        let withoutURL = viewModel.webView(
            viewModel.webView,
            createWebViewWith: WKWebViewConfiguration(),
            for: StubNewWindowNavigationAction(request: requestWithoutURL),
            windowFeatures: features
        )

        #expect(created == nil)
        #expect(withoutURL == nil)
        #expect(opener.openedURLs.map(\.url) == [url])
    }
}
