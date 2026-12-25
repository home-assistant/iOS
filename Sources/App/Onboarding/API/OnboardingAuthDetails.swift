import Foundation
import Shared

class OnboardingAuthDetails: Equatable {
    /// The login page of the server, and the client the app logs in as.
    let request: HAAuthorizationRequest
    var exceptions: SecurityExceptions = .init()
    var clientCertificate: ClientCertificate?
    /// The addresses the client certificate may be shown to. `nil` for whoever asks, a sign-on service on
    /// another host for one.
    var clientCertificateURLs: [URL]?
    /// Whether to go on without a client certificate when the server asks for one there is none of: some ask
    /// and do without.
    var continuesWithoutClientCertificate = false

    /// The login page.
    var url: URL { request.url }

    init(baseURL: URL) throws {
        let serverURL = baseURL.serverBaseURL()
        guard var components = URLComponents(url: serverURL, resolvingAgainstBaseURL: false) else {
            throw OnboardingAuthError(kind: .invalidURL)
        }

        let client = HAAuthClient.homeAssistant(isDebug: Current.appConfiguration == .debug)

        components.path = "/auth/authorize"
        components.queryItems = [
            URLQueryItem(name: "response_type", value: "code"),
            URLQueryItem(name: "client_id", value: client.clientID),
            URLQueryItem(name: "redirect_uri", value: client.redirectURI),
        ]

        guard let authURL = components.url else {
            throw OnboardingAuthError(kind: .invalidURL)
        }

        // The address is built here rather than by HAAuthKit, which refuses one without a host: what
        // onboarding does with an address the user mistyped is decided by the steps that follow.
        self.request = HAAuthorizationRequest(url: authURL, serverURL: serverURL, client: client)
    }

    static func == (lhs: OnboardingAuthDetails, rhs: OnboardingAuthDetails) -> Bool {
        lhs.request == rhs.request &&
            lhs.exceptions == rhs.exceptions &&
            lhs.clientCertificate == rhs.clientCertificate &&
            lhs.clientCertificateURLs == rhs.clientCertificateURLs &&
            lhs.continuesWithoutClientCertificate == rhs.continuesWithoutClientCertificate
    }
}
