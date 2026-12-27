import Foundation
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import SwiftUI
import Testing
import UIKit

/// While the server is out of reach a banner says so above the app's own pages, with a way to
/// reach for it now; once it answers the banner is gone.
///
/// `.sharedState`: installs a server in `Current`, swaps `Current.entityComponentIcons` and writes
/// the native home's cache file.
@Suite(.sharedState)
@MainActor
struct NativeHomeConnectionBannerTests {
    @Test func theBannerNamesTheServerAndOffersToTryAgain() async {
        var retried = 0
        let driver = await SwiftUIScreenDriver.show(
            NativeHomeConnectionBanner(serverName: "Cabin") { retried += 1 },
            inNavigationStack: false
        )
        defer { driver.close() }

        let labels = await driver.accessibilityLabels()
        #expect(labels.contains(L10n.NativeHome.Connection.disconnected("Cabin")))
        let tapped = await driver.tapButton(titled: FrontendStrings.uiPanelConfigZhaAddDevicePageSearchAgain)
        #expect(tapped)
        #expect(retried == 1)
    }

    @Test func theBannerIsOverThePagesWhileTheServerIsOutOfReachAndGoneOnceItAnswers() async throws {
        let previousIcons = Current.entityComponentIcons
        Current.entityComponentIcons = { NativeHomeIconsStub() }
        defer { Current.entityComponentIcons = previousIcons }
        let stub = NativeHomeServerStub()
        stub.failing = ["config/area_registry/list"]
        let viewModel = NativeHomeViewModel(server: stub.server)
        let message = L10n.NativeHome.Connection.disconnected(stub.server.info.name)
        let suite = "NativeHomeConnectionBannerTests.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suite))
        let configuration = NativeHomeConfiguration(defaults: defaults)
        configuration.disconnectedStyle = .banner
        let driver = await SwiftUIScreenDriver.show(
            Text(verbatim: "Page").modifier(NativeHomeConnectionBannerModifier(
                viewModel: viewModel,
                configuration: configuration
            )),
            inNavigationStack: true
        )
        defer {
            defaults.removePersistentDomain(forName: suite)
            driver.close()
            viewModel.stop()
            NativeHomeCache.remove(serverId: stub.server.identifier.rawValue)
        }

        // Connected, or not followed yet, there is no banner.
        let labelsBefore = await driver.accessibilityLabels()
        #expect(!labelsBefore.contains(message))

        await viewModel.start()
        try #require(viewModel.connectionStatus == .disconnected)
        await driver.settle()
        let labels = await driver.accessibilityLabels()
        #expect(labels.contains(message))

        stub.failing = []
        let tapped = await driver.tapButton(titled: FrontendStrings.uiPanelConfigZhaAddDevicePageSearchAgain)
        #expect(tapped)
        let connected = await driver.waitUntil { viewModel.connectionStatus == .connected }
        #expect(connected)
        // The banner leaves with an animation.
        var labelsAfter = await driver.accessibilityLabels()
        for _ in 0 ..< 50 where labelsAfter.contains(message) {
            try await Task.sleep(for: .milliseconds(100))
            labelsAfter = await driver.accessibilityLabels()
        }
        #expect(!labelsAfter.contains(message))
    }

    @Test func theLaunchScreenStaysUpUntilThereIsSomethingToShow() async throws {
        let previousIcons = Current.entityComponentIcons
        Current.entityComponentIcons = { NativeHomeIconsStub() }
        defer { Current.entityComponentIcons = previousIcons }
        let stub = NativeHomeServerStub(installsAPI: false)
        let viewModel = NativeHomeViewModel(server: stub.server)
        let launchSplash = LaunchSplashOverlayState()
        let driver = await SwiftUIScreenDriver.show(
            Text(verbatim: "Page").modifier(NativeHomeChrome(viewModel: viewModel, launchSplash: launchSplash)),
            inNavigationStack: true
        )
        defer {
            viewModel.router.dismissAll()
            driver.close()
            viewModel.stop()
            NativeHomeCache.remove(serverId: stub.server.identifier.rawValue)
        }

        // The pages are on screen and follow the server, which has yet to be reached.
        await driver.settle()
        #expect(launchSplash.phase == .waiting)

        stub.installAPI()
        let drawn = await driver.waitUntil { viewModel.dashboard != nil }
        try #require(drawn)
        let faded = await driver.waitUntil { launchSplash.phase == .fadingOut(logoFrame: nil) }
        #expect(faded)
    }

    @Test func theLaunchScreenMakesWayForWordThatTheServerIsOutOfReach() async throws {
        let previousIcons = Current.entityComponentIcons
        Current.entityComponentIcons = { NativeHomeIconsStub() }
        defer { Current.entityComponentIcons = previousIcons }
        let stub = NativeHomeServerStub()
        stub.failing = ["config/area_registry/list"]
        let viewModel = NativeHomeViewModel(server: stub.server)
        let launchSplash = LaunchSplashOverlayState()
        let driver = await SwiftUIScreenDriver.show(
            Text(verbatim: "Page").modifier(NativeHomeChrome(viewModel: viewModel, launchSplash: launchSplash)),
            inNavigationStack: true
        )
        defer {
            viewModel.router.dismissAll()
            driver.close()
            viewModel.stop()
            NativeHomeCache.remove(serverId: stub.server.identifier.rawValue)
        }

        let faded = await driver.waitUntil { launchSplash.phase == .fadingOut(logoFrame: nil) }
        #expect(faded)
        #expect(viewModel.dashboard == nil)
    }
}
