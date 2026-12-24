import Foundation
@testable import HomeAssistant
import SafariServices
@testable import Shared
import Testing
import UIKit

/// A My Home Assistant link is followed in the app's own pages while they stand where the web
/// frontend would, and opens the website in Safari, as ever, otherwise.
@MainActor
struct IncomingURLHandlerMyLinksTests {
    private func handler(nativeHome: Bool) -> (IncomingURLHandler, MockAppCoordinator, () -> [URL]) {
        let coordinator = MockAppCoordinator()
        let handler = IncomingURLHandler(coordinator: coordinator)
        var opened: [URL] = []
        handler.isNativeHomeEnabled = { nativeHome }
        handler.openMyLinkNatively = { opened.append($0) }
        return (handler, coordinator, { opened })
    }

    @Test(arguments: [
        "https://my.home-assistant.io/redirect/config_energy/",
        "https://my.home-assistant.io/redirect/lovelace_dashboards/?mobile=1",
        "https://my.home-assistant.io/redirect/config_flow_start/?domain=hue",
    ])
    func withTheNativePagesOnALinkIsFollowedInThem(address: String) throws {
        let (handler, coordinator, opened) = handler(nativeHome: true)
        let url = try #require(URL(string: address))

        #expect(handler.handle(url: url))

        #expect(opened() == [url])
        #expect(coordinator.presentedViewControllers.isEmpty)
    }

    @Test func aLinkThatArrivesAsAnActivityIsFollowedInThemToo() throws {
        let (handler, coordinator, opened) = handler(nativeHome: true)
        let activity = NSUserActivity(activityType: NSUserActivityTypeBrowsingWeb)
        activity.webpageURL = URL(string: "https://my.home-assistant.io/redirect/energy/")

        #expect(handler.handle(userActivity: activity))

        #expect(opened() == [activity.webpageURL].compactMap { $0 })
        #expect(coordinator.presentedViewControllers.isEmpty)
    }

    @Test func withTheNativePagesOffALinkOpensTheWebsiteInSafari() throws {
        let (handler, coordinator, opened) = handler(nativeHome: false)
        let url = try #require(URL(string: "https://my.home-assistant.io/redirect/config_energy/"))

        #expect(handler.handle(url: url))

        #expect(opened().isEmpty)
        #expect(coordinator.presentedViewControllers.count == 1)
        #expect(coordinator.presentedViewControllers.first is SFSafariViewController)
    }

    /// The website's other pages are not links to follow: they open in Safari either way.
    @Test func theWebsitesOtherPagesOpenInSafari() throws {
        let (handler, coordinator, opened) = handler(nativeHome: true)
        let url = try #require(URL(string: "https://my.home-assistant.io/faq.html"))

        #expect(handler.handle(url: url))

        #expect(opened().isEmpty)
        #expect(coordinator.presentedViewControllers.first is SFSafariViewController)
    }
}
