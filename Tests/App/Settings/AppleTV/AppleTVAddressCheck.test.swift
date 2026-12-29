import Foundation
import HADevicePairing
@testable import HomeAssistant
import OHHTTPStubs
import OHHTTPStubsSwift
@testable import Shared
import SharedTesting
import Testing

/// Whether an Apple TV could use an address. HTTP stubs are process-wide.
@Suite(.sharedState)
struct AppleTVAddressCheckTests {
    private static let host = "apple-tv-check.example.com"
    private let url = URL(string: "https://\(Self.host)")!

    private func answer(_ response: @escaping () -> HTTPStubsResponse) async -> AppleTVAddressCheck.Answer {
        let descriptor = stub(condition: isHost(Self.host) && isPath("/manifest.json")) { _ in response() }
        defer { HTTPStubs.removeStub(descriptor) }
        return await AppleTVAddressCheck().ask(url)
    }

    @Test func homeAssistantIsFoundByItsManifest() async {
        let found = await answer { HTTPStubsResponse(jsonObject: [:], statusCode: 200, headers: nil) }
        #expect(found == .found)
        let other = await answer { HTTPStubsResponse(jsonObject: [:], statusCode: 404, headers: nil) }
        #expect(other == .notFound)
    }

    @Test(arguments: [
        (URLError.Code.clientCertificateRequired, AppleTVAddressCheck.Answer.clientCertificateRequired),
        (.clientCertificateRejected, .clientCertificateRequired),
        (.timedOut, .notFound),
    ])
    func anAddressThatFailsSaysWhy(code: URLError.Code, expected: AppleTVAddressCheck.Answer) async {
        let answer = await answer { HTTPStubsResponse(error: URLError(code)) }
        #expect(answer == expected)
    }

    /// The check the app really does.
    @MainActor
    @Test func anEnteredAddressIsAskedBeforeTheLogin() async {
        let descriptor = stub(condition: isHost(Self.host)) { _ in
            HTTPStubsResponse(jsonObject: [:], statusCode: 404, headers: nil)
        }
        defer { HTTPStubs.removeStub(descriptor) }
        let model = AppleTVSignInModel(offer: PairingOffer(
            deviceName: "",
            hosts: [],
            port: 1,
            publicKey: Data(),
            sessionID: Data()
        ))
        await model.signIn(toAddress: url)
        #expect(model.error == .notFound(address: url.absoluteString))
        #expect(model.login == nil)
    }

    /// As the Apple TV would: it has none.
    @Test func noCertificateIsShownWhenOneIsAskedFor() {
        let delegate = AppleTVAddressCheck.SessionDelegate(exceptions: SecurityExceptions())
        #expect(!delegate.wasAskedForCertificate)
        #expect(disposition(of: NSURLAuthenticationMethodHTTPBasic, from: delegate) == .performDefaultHandling)
        #expect(!delegate.wasAskedForCertificate)
        #expect(disposition(of: NSURLAuthenticationMethodClientCertificate, from: delegate) == .performDefaultHandling)
        #expect(delegate.wasAskedForCertificate)
    }

    private func disposition(
        of method: String,
        from delegate: AppleTVAddressCheck.SessionDelegate
    ) -> URLSession.AuthChallengeDisposition? {
        final class Sender: NSObject, URLAuthenticationChallengeSender {
            func use(_ credential: URLCredential, for challenge: URLAuthenticationChallenge) {}
            func continueWithoutCredential(for challenge: URLAuthenticationChallenge) {}
            func cancel(_ challenge: URLAuthenticationChallenge) {}
        }
        let challenge = URLAuthenticationChallenge(
            protectionSpace: URLProtectionSpace(
                host: Self.host,
                port: 443,
                protocol: "https",
                realm: nil,
                authenticationMethod: method
            ),
            proposedCredential: nil,
            previousFailureCount: 0,
            failureResponse: nil,
            error: nil,
            sender: Sender()
        )
        var result: URLSession.AuthChallengeDisposition?
        var hasCredential = false
        delegate.urlSession(.shared, didReceive: challenge) { disposition, credential in
            result = disposition
            hasCredential = credential != nil
        }
        return hasCredential ? nil : result
    }
}
