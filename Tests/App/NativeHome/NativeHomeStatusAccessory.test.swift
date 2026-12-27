import Foundation
import HADashboardKit
import HADashboardPanelsKit
import HAKit
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import SwiftUI
import Testing

/// What is said over the tab bar about the server: how its startup is going, and that it is out of
/// reach, with a way to reach for it now.
///
/// `.sharedState`: installs a server in `Current`, swaps `Current.entityComponentIcons`, writes the
/// native home's cache file and draws in windows of its own.
@Suite(.sharedState)
@MainActor
struct NativeHomeStatusAccessoryTests {
    private let strings = DashboardStartupStrings.app

    // MARK: - The startup

    @available(iOS 26.0, *)
    @Test func aStartingServerIsSaidToBeWithItsDetailsToOpen() async {
        var opened = 0
        let driver = await SwiftUIScreenDriver.show(
            NativeHomeStartupAccessory(
                notice: .starting,
                progress: progress(phase: "setup", done: 1, total: 3),
                strings: strings,
                onDetails: { opened += 1 }
            ),
            inNavigationStack: false
        )
        defer { driver.close() }

        let labels = await driver.accessibilityLabels()
        #expect(labels.contains(FrontendStrings.uiStartupProgressStarting))
        #expect(labels.contains(FrontendStrings.format(
            FrontendStrings.uiStartupProgressIntegrations,
            ["done": 1, "total": 3]
        )))
        let tapped = await driver.tapButton(titled: FrontendStrings.uiNotificationToastDetails)
        #expect(tapped)
        #expect(opened == 1)
    }

    @available(iOS 26.0, *)
    @Test(arguments: [0, 1, 2])
    func aStartedServerIsSaidToBeWithWhatFailed(issues: Int) async {
        let driver = await SwiftUIScreenDriver.show(
            NativeHomeStartupAccessory(
                notice: .started(issues: issues),
                progress: progress(phase: "running", done: 3, total: 3),
                strings: strings,
                onDetails: nil
            ),
            inNavigationStack: false
        )
        defer { driver.close() }

        let labels = await driver.accessibilityLabels()
        #expect(labels.contains(strings.notice(.started(issues: issues)).message))
        // The line under it is about a startup that is under way, and nobody is offered its details.
        #expect(!labels.contains(FrontendStrings.uiStartupProgressStartingSecondary))
        #expect(!labels.contains(FrontendStrings.uiNotificationToastDetails))
    }

    @available(iOS 26.0, *)
    @Test func howFarAStartupHasComeFitsTheBar() {
        let untold = StartupProgressView(progress: nil, coreState: .notRunning)
        #expect(
            NativeHomeStartupAccessory.detail(of: untold, strings: strings)
                == FrontendStrings.uiStartupProgressStartingSecondary
        )
        #expect(
            NativeHomeStartupAccessory.detail(of: progress(phase: "setup", done: 2, total: 5), strings: strings)
                == FrontendStrings.format(FrontendStrings.uiStartupProgressIntegrations, ["done": 2, "total": 5])
        )
        #expect(
            NativeHomeStartupAccessory.detail(of: progress(phase: "wrap_up", done: 5, total: 5), strings: strings)
                == FrontendStrings.uiStartupProgressPhaseWrapUp
        )
    }

    // MARK: - Out of reach

    @available(iOS 26.0, *)
    @Test func tryingAgainIsShownWhileItLastsAndTheButtonComesBack() async {
        var retried = 0
        let driver = await SwiftUIScreenDriver.show(
            NativeHomeDisconnectedAccessory(serverName: "Cabin") { retried += 1 },
            inNavigationStack: false
        )
        defer { driver.close() }

        let labels = await driver.accessibilityLabels()
        #expect(labels.contains(FrontendStrings.uiPanelConfigCloudAccountNotConnected))
        #expect(labels.contains(L10n.NativeHome.Connection.Lost.reconnecting("Cabin")))

        let tapped = await driver.tapButton(titled: FrontendStrings.uiPanelConfigZhaAddDevicePageSearchAgain)
        #expect(tapped)
        let reached = await driver.waitUntil { retried == 1 }
        #expect(reached)
        let retrying = await waitForLabels(of: driver) { $0.contains(L10n.NativeHome.Connection.Lost.retrying) }
        #expect(retrying)
        let back = await waitForLabels(of: driver) {
            $0.contains(FrontendStrings.uiPanelConfigCloudAccountNotConnected) && $0
                .contains(FrontendStrings.uiPanelConfigZhaAddDevicePageSearchAgain)
        }
        #expect(back)
    }

    @available(iOS 26.0, *)
    @Test func aTryThatIsNeverAnsweredEndsByItself() async {
        let driver = await SwiftUIScreenDriver.show(
            NativeHomeDisconnectedAccessory(serverName: "Cabin") {
                try? await Task.sleep(for: .seconds(60))
            },
            inNavigationStack: false
        )
        defer { driver.close() }

        let tapped = await driver.tapButton(titled: FrontendStrings.uiPanelConfigZhaAddDevicePageSearchAgain)
        #expect(tapped)
        let retrying = await waitForLabels(of: driver) { $0.contains(L10n.NativeHome.Connection.Lost.retrying) }
        #expect(retrying)
        let back = await waitForLabels(of: driver) {
            $0.contains(FrontendStrings.uiPanelConfigZhaAddDevicePageSearchAgain)
        }
        #expect(back)
    }

    // MARK: - Over the tab bar

    @available(iOS 26.1, *)
    @Test func theTabBarSaysTheServerIsStartingAndOpensTheDetails() async throws {
        try await withTabs { stub, viewModel, driver in
            stub.replies["get_config"] = HAData(value: ["components": ["lovelace"], "state": "NOT_RUNNING"])
            await viewModel.start()
            try #require(viewModel.startup.notice == .starting)

            let said = await waitForLabels(of: driver) { $0.contains(FrontendStrings.uiStartupProgressStarting) }
            #expect(said)
            let tapped = await driver.tapButton(titled: FrontendStrings.uiNotificationToastDetails)
            #expect(tapped)
            #expect(viewModel.isShowingStartupDetails)
            let shown = await driver.waitUntil { driver.presented != nil }
            #expect(shown)

            // What a link does before it is followed: every presentation is asked to go.
            AppPresentationDismisser.shared.dismissAll()
            #expect(!viewModel.isShowingStartupDetails)
            let closed = await driver.waitUntil { driver.presented == nil }
            #expect(closed)
        }
    }

    @available(iOS 26.1, *)
    @Test func theTabBarSaysTheServerIsOutOfReachUntilItAnswers() async throws {
        try await withTabs { stub, viewModel, driver in
            stub.failing = ["config/area_registry/list"]
            await viewModel.start()
            try #require(viewModel.connectionStatus == .disconnected)
            let said = await waitForLabels(of: driver) {
                $0.contains(FrontendStrings.uiPanelConfigCloudAccountNotConnected)
            }
            #expect(said)

            stub.failing = []
            let tapped = await driver.tapButton(titled: FrontendStrings.uiPanelConfigZhaAddDevicePageSearchAgain)
            #expect(tapped)
            let connected = await driver.waitUntil { viewModel.connectionStatus == .connected }
            #expect(connected)
        }
    }

    @available(iOS 26.1, *)
    @Test func nothingIsSaidOverTheTabBarWhileTheExperimentIsOff() async throws {
        try await withTabs(isEnabled: false) { stub, viewModel, driver in
            stub.failing = ["config/area_registry/list"]
            await viewModel.start()
            try #require(viewModel.connectionStatus == .disconnected)
            let labels = await driver.accessibilityLabels()
            #expect(!labels.contains(FrontendStrings.uiPanelConfigCloudAccountNotConnected))
        }
    }

    // MARK: - Where there is no tab bar to say it over

    /// iOS 26.0's tab bar, which cannot have an accessory come and go, and a page over the tabs.
    @available(iOS 26.0, *)
    @Test(arguments: [NativeHomeChrome.Level.tabs(isCovered: false), .cover])
    func withoutTheTabBarsAccessoryItIsSaidAboveThePage(level: NativeHomeChrome.Level) async throws {
        try await withTabs(level: level, hasTabBarAccessory: false) { stub, viewModel, driver in
            stub.replies["get_config"] = HAData(value: ["components": ["lovelace"], "state": "NOT_RUNNING"])
            await viewModel.start()
            try #require(viewModel.startup.notice == .starting)
            let said = await waitForLabels(of: driver) { $0.contains(FrontendStrings.uiStartupProgressStarting) }
            #expect(said)
            let tapped = await driver.tapButton(titled: FrontendStrings.uiNotificationToastDetails)
            #expect(tapped)
            let shown = await driver.waitUntil { driver.presented != nil }
            #expect(shown)
            viewModel.isShowingStartupDetails = false
            let closed = await driver.waitUntil { driver.presented == nil }
            #expect(closed)

            stub.failing = ["config/area_registry/list"]
            await viewModel.reload()
            try #require(viewModel.connectionStatus == .disconnected)
            let lost = await waitForLabels(of: driver) {
                $0.contains(FrontendStrings.uiPanelConfigCloudAccountNotConnected)
            }
            #expect(lost)
            stub.failing = []
            let retried = await driver.tapButton(titled: FrontendStrings.uiPanelConfigZhaAddDevicePageSearchAgain)
            #expect(retried)
            let connected = await driver.waitUntil { viewModel.connectionStatus == .connected }
            #expect(connected)
        }
    }

    /// A page over the tabs has word of its own whatever the tab bar can do.
    @available(iOS 26.1, *)
    @Test func aPageOverTheTabsSaysTheServerIsOutOfReach() async throws {
        try await withTabs(level: .cover) { stub, viewModel, driver in
            stub.failing = ["config/area_registry/list"]
            await viewModel.start()
            try #require(viewModel.connectionStatus == .disconnected)
            let said = await waitForLabels(of: driver) {
                $0.contains(FrontendStrings.uiPanelConfigCloudAccountNotConnected)
            }
            #expect(said)
        }
    }

    @available(iOS 26.0, *)
    @Test func theTabsShowNoDetailsWhileAPageCoversThem() async throws {
        try await withTabs(level: .tabs(isCovered: true)) { stub, viewModel, driver in
            stub.replies["get_config"] = HAData(value: ["components": ["lovelace"], "state": "NOT_RUNNING"])
            await viewModel.start()
            viewModel.isShowingStartupDetails = true
            await driver.settle()
            #expect(driver.presented == nil)
        }
    }

    // MARK: - Helpers

    private func progress(phase: String, done: Int, total: Int) -> StartupProgressView {
        StartupProgressView(
            progress: BootstrapProgress(value: [
                "phase": .string(phase),
                "elapsed": 12,
                "integrations": ["total": .number(Double(total)), "done": .number(Double(done)), "failed": []],
                "active": [:],
            ]),
            coreState: .notRunning
        )
    }

    /// Reads what is on screen until `condition` holds of it, for up to ten seconds.
    private func waitForLabels(of driver: SwiftUIScreenDriver, until condition: ([String]) -> Bool) async -> Bool {
        let deadline = Date().addingTimeInterval(10)
        while await !condition(driver.accessibilityLabels()) {
            if Date() > deadline {
                return false
            }
        }
        return true
    }

    /// Draws tabs with what is said about their server, as on an iOS with or without an accessory
    /// for the tab bar that comes and goes.
    @available(iOS 26.0, *)
    private func withTabs(
        isEnabled: Bool = true,
        level: NativeHomeChrome.Level = .tabs(isCovered: false),
        hasTabBarAccessory: Bool = true,
        _ body: (NativeHomeServerStub, NativeHomeViewModel, SwiftUIScreenDriver) async throws -> Void
    ) async throws {
        let previousIcons = Current.entityComponentIcons
        Current.entityComponentIcons = { NativeHomeIconsStub() }
        defer { Current.entityComponentIcons = previousIcons }
        let stub = NativeHomeServerStub()
        let viewModel = NativeHomeViewModel(server: stub.server)
        let suite = "NativeHomeStatusAccessoryTests.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suite))
        let driver = await SwiftUIScreenDriver.show(
            TabView {
                Text(verbatim: "Page")
                    .tabItem { Text(verbatim: "Home") }
            }
            .modifier(NativeHomeStatusAccessoryModifier(
                viewModel: viewModel,
                level: level,
                hasTabBarAccessory: hasTabBarAccessory,
                configuration: NativeHomeConfiguration(defaults: defaults),
                nativeHome: NativeHomeState(isEnabled: isEnabled)
            )),
            size: CGSize(width: 390, height: 844),
            inNavigationStack: false
        )
        defer {
            defaults.removePersistentDomain(forName: suite)
            driver.host.dismiss(animated: false)
            driver.close()
            viewModel.stop()
            NativeHomeCache.remove(serverId: stub.server.identifier.rawValue)
        }
        try await body(stub, viewModel, driver)
    }
}
