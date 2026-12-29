import Foundation
@testable import HomeAssistant
import Testing

@MainActor
struct NewWindowPageTests {
    @Test func aPageSurvivesTheActivityThatCarriesIt() {
        let page = NewWindowPage(serverId: "abc", path: "/energy")

        #expect(page.activity.activityType == SceneActivity.webView.activityIdentifier)
        // What sends the request to the app's main kind of window.
        #expect(page.activity.targetContentIdentifier == SceneActivity.webView.activityIdentifier)
        #expect(NewWindowPage(activity: page.activity) == page)
    }

    @Test func aWindowAskedForWithoutAPageHasNone() {
        #expect(NewWindowPage(activity: SceneActivity.webView.activity(with: [:])) == nil)
        #expect(NewWindowPage(activity: SceneActivity.webView.activity(with: ["server": "abc"])) == nil)
        #expect(NewWindowPage(
            activity: SceneActivity.settings.activity(with: ["server": "abc", "path": "/energy"])
        ) == nil)
    }
}
