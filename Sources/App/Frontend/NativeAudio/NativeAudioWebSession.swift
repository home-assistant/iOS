import Alamofire
import AVFoundation
import Shared
import WebKit

/// Only identities actually handed to WebKit are eligible for a same-origin media handoff.
@MainActor
final class NativeAudioWebSession {
    private var credentials: [NativeAudioOrigin: URLCredential] = [:]

    func record(
        challenge: URLAuthenticationChallenge,
        disposition: URLSession.AuthChallengeDisposition,
        credential: URLCredential?
    ) {
        let space = challenge.protectionSpace
        guard space.authenticationMethod == NSURLAuthenticationMethodClientCertificate,
              disposition == .useCredential,
              let credential,
              let origin = NativeAudioOrigin(scheme: space.protocol ?? "https", host: space.host, port: space.port) else {
            return
        }
        credentials[origin] = credential
    }

    func context(server: Server, origin: NativeAudioOrigin, webView: WKWebView) async -> NativeAudioMediaContext {
        let cookies = await withCheckedContinuation { continuation in
            webView.configuration.websiteDataStore.httpCookieStore.getAllCookies {
                continuation.resume(returning: $0)
            }
        }
        return NativeAudioMediaContext(
            server: server, origin: origin, cookies: cookies, credential: credentials[origin]
        )
    }
}
