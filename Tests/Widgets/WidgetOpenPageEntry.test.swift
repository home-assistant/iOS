@testable import HomeAssistant

import AppIntents
import Foundation
@testable import Shared
import SharedTesting
import SwiftUI
import Testing
import WidgetKit

/// Where a tap on the Open Page widget leads. `.isolatedEnvironment`: each test installs its own servers.
@Suite(.isolatedEnvironment)
struct WidgetOpenPageEntryTests {
    // MARK: - Tiles

    @Test func anEmptyEntryHasNoTiles() {
        #expect(WidgetOpenPageEntry().tiles.isEmpty)
    }

    /// The lock screen draws the sample page while widget data is hidden there. A link on it would open
    /// that page on the first server instead of the configured one (#6395).
    @Test func aSamplePageHasNoLink() {
        installServers()
        let entry = WidgetOpenPageEntry(
            pages: [page(path: "lovelace", serverId: WidgetPreviewSample.serverId)],
            isPreview: true
        )

        #expect(entry.tiles.map(\.interactionType) == [.opensApp])
    }

    /// The configured page keeps its link, to its own server even when that isn't the first one.
    @Test func aConfiguredPageLinksToItsOwnServer() throws {
        installServers()
        let entry = WidgetOpenPageEntry(pages: [page(path: "garden", serverId: "second")])
        let url = try #require(AppConstants.openPageDeeplinkURL(path: "garden", serverId: "second"))

        #expect(entry.tiles.map(\.interactionType) == [.widgetURL(url)])
    }

    /// A tile without a link is drawn as it is, not replaced by the "unknown configuration" text.
    @available(iOS 17, *)
    @Test(arguments: [WidgetFamily.accessoryCircular, .systemSmall])
    @MainActor func aTileWithoutALinkIsDrawnUnchanged(family: WidgetFamily) throws {
        let model = WidgetBasicViewModel(
            id: "page",
            title: "Page",
            subtitle: nil,
            interactionType: .opensApp,
            icon: .cogOutlineIcon
        )
        let content = WidgetTileInteraction(type: .button, family: family).content(
            model: model,
            sizeStyle: .compressed,
            tile: AnyView(Color.red.frame(width: 21, height: 13))
        )

        let image = try #require(ImageRenderer(content: content).uiImage)

        #expect(image.size == CGSize(width: 21, height: 13))
    }

    // MARK: - Taps outside a link

    /// A tap with no configuration must leave the app where it would normally open.
    @Test @MainActor func aTapWithoutAWidgetConfigurationOpensNoURL() {
        let activity = NSUserActivity(activityType: HAApp.openPageWidgetActivityType)
        var openedURLs: [URL] = []

        HAApp.handleOpenPageWidget(userActivity: activity) { openedURLs.append($0) }

        #expect(openedURLs.isEmpty)
    }

    @available(iOS 17, *)
    @Test func theConfiguredPageOpensOnItsOwnServer() throws {
        installServers()
        let url = try #require(AppConstants.openPageDeeplinkURL(path: "garden", serverId: "second"))

        #expect(intent(pages: [page(path: "garden", serverId: "second")]).launchURL == url)
    }

    /// Nothing to open for sure, so the app opens where it normally does.
    @available(iOS 17, *)
    @Test func anythingButOnePageOnAKnownServerOpensNoPage() {
        installServers()

        #expect(intent(pages: nil).launchURL == nil)
        #expect(intent(pages: []).launchURL == nil)
        #expect(intent(pages: [page(path: "garden", serverId: "removed")]).launchURL == nil)
        #expect(intent(pages: [
            page(path: "garden", serverId: "first"),
            page(path: "energy", serverId: "second"),
        ]).launchURL == nil)
    }

    /// The app only hears about the tap under the name WidgetKit gives it, and only if it declares it.
    @available(iOS 17, *)
    @Test @MainActor func theAppIsRegisteredForTheWidgetsActivity() throws {
        let declared = try #require(
            Bundle(for: AppDelegate.self).object(forInfoDictionaryKey: "NSUserActivityTypes") as? [String]
        )

        #expect(HAApp.openPageWidgetActivityType == WidgetOpenPageAppIntent.persistentIdentifier)
        #expect(declared.contains(HAApp.openPageWidgetActivityType))
    }

    // MARK: - Helpers

    @available(iOS 17, *)
    private func intent(pages: [PageAppEntity]?) -> WidgetOpenPageAppIntent {
        let intent = WidgetOpenPageAppIntent()
        intent.pages = pages
        return intent
    }

    private func installServers() {
        let servers = FakeServerManager()
        servers.add(identifier: .init(rawValue: "first"), serverInfo: .fake())
        servers.add(identifier: .init(rawValue: "second"), serverInfo: .fake())
        Current.servers = servers
    }

    private func page(path: String, serverId: String) -> PageAppEntity {
        PageAppEntity(
            id: PageAppEntity.makeId(serverId: serverId, panelPath: path),
            panel: .init(icon: nil, title: "Page", path: path, component: "lovelace", showInSidebar: true),
            serverId: serverId
        )
    }
}
