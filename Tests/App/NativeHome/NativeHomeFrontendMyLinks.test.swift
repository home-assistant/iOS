import Foundation
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import Testing
import UIKit

/// The app's own pages follow a My Home Assistant link the app was opened with.
///
/// `.sharedState`: installs a server in `Current`.
@Suite(.sharedState)
@MainActor
struct NativeHomeFrontendMyLinksTests {
    @Test func aMyLinkIsFollowedOnceThePagesAreKnown() async throws {
        let previousIcons = Current.entityComponentIcons
        Current.entityComponentIcons = { NativeHomeIconsStub() }
        defer { Current.entityComponentIcons = previousIcons }
        let stub = NativeHomeServerStub()
        let viewModel = NativeHomeViewModel(server: stub.server)
        let frontend = NativeHomeFrontend(viewModel: viewModel) {}
        defer {
            viewModel.stop()
            NativeHomeCache.remove(serverId: stub.server.identifier.rawValue)
        }
        await viewModel.start()

        // Not a link of the website's redirects: nothing is done with it.
        let other = try #require(URL(string: "https://www.home-assistant.io/redirect/config"))
        let followedOther = frontend.open(myLink: other)
        #expect(!followedOther)
        #expect(viewModel.router.unsupportedAction == nil)

        let link = try #require(URL(string: "https://my.home-assistant.io/redirect/nope/"))
        let followed = frontend.open(myLink: link)
        #expect(followed)
        let deadline = Date().addingTimeInterval(10)
        while viewModel.router.unsupportedAction == nil, Date() < deadline {
            try? await Task.sleep(for: .milliseconds(20))
        }
        #expect(viewModel.router.unsupportedAction?.title == L10n.NativeHome.MyLink.title)
        #expect(viewModel.router.unsupportedAction?.message == DashboardsStrings.app.myLinks.notSupported)
    }
}
