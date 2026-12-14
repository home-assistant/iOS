@testable import HomeAssistant
@testable import Shared
import SharedTesting
import Testing
import UIKit

/// Whether the web view asks the user to choose how the server may be reached on the local network: a
/// server with an HTTPS address always has a secure option, so it is settled without asking.
@Suite(.sharedState)
@MainActor
struct WebViewControllerOnboardingTests {
    private func makeSUT(
        url: String,
        level: ConnectionSecurityLevel
    ) -> WebViewController {
        WebViewController(server: .fake { info in
            info.connection.set(address: URL(string: url), for: .external)
            info.connection.connectionAccessSecurityLevel = level
        })
    }

    @Test func aServerWithAnHTTPSAddressIsMadeMostSecureWithoutAsking() {
        let sut = makeSUT(url: "https://127.0.0.1:9", level: .undefined)

        sut.checkForLocalSecurityLevelDecisionNeeded()

        #expect(sut.server.info.connection.connectionAccessSecurityLevel == .mostSecure)
    }

    @Test func aChoiceAlreadyMadeIsLeftAlone() {
        let previousPermission = Current.location.permissionStatus
        Current.location.permissionStatus = { .authorizedWhenInUse }
        defer { Current.location.permissionStatus = previousPermission }
        let https = makeSUT(url: "https://127.0.0.1:9", level: .lessSecure)
        let http = makeSUT(url: "http://127.0.0.1:9", level: .lessSecure)

        https.checkForLocalSecurityLevelDecisionNeeded()
        http.checkForLocalSecurityLevelDecisionNeeded()

        #expect(https.server.info.connection.connectionAccessSecurityLevel == .lessSecure)
        #expect(http.server.info.connection.connectionAccessSecurityLevel == .lessSecure)
    }
}
