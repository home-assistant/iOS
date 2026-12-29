@testable import HomeAssistant
@testable import Shared
import SharedTesting
import Testing
import UIKit

/// A web view controller brought back from a saved window: it shows the server and page that were saved,
/// falls back to the first server, and can't be made at all without one.
///
/// `.sharedState`: the fallback server comes from the process-wide `Current.servers`.
@Suite(.sharedState)
@MainActor
struct WebViewControllerRestorationTests {
    @Test func aSavedWindowReopensItsServerAndPage() throws {
        let servers = FakeServerManager.loopback(2)
        Current.servers = servers
        let saved = servers.all[1]
        let lastURL = try #require(URL(string: "http://homeassistant.invalid:8123/lovelace/2"))
        let activity = NSUserActivity(activityType: "test")
        activity.userInfo = [
            RestorableStateKey.server.rawValue: saved.identifier.rawValue,
            RestorableStateKey.lastURL.rawValue: lastURL,
        ]

        let sut = try #require(WebViewController(restoring: .userActivity(activity)))

        #expect(sut.server.identifier == saved.identifier)
        #expect(sut.initialURL == lastURL)
    }

    @Test func withoutASavedWindowTheFirstServerIsShown() throws {
        let servers = FakeServerManager.loopback(2)
        Current.servers = servers

        let sut = try #require(WebViewController(restoring: nil))

        #expect(sut.server.identifier == servers.all[0].identifier)
        #expect(sut.initialURL == nil)
    }

    @Test func withoutAnyServerThereIsNothingToShow() {
        Current.servers = FakeServerManager.loopback(0)

        #expect(WebViewController(restoring: nil) == nil)
    }
}
