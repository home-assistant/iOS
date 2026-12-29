import Foundation
import HADashboardKit
import HAKit
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import Testing

/// What the native home says about its server: nothing while it answers, that it is being reached
/// while it is on its way, and that it is out of reach once it has been away for a while or could
/// not be read.
///
/// `.sharedState`: installs a server in `Current`, swaps `Current.entityComponentIcons` and writes
/// the native home's cache file.
@Suite(.sharedState)
@MainActor
struct NativeHomeViewModelConnectionTests {
    @Test func nothingIsSaidAboutAServerThatIsNotFollowed() async throws {
        try await withViewModel { _, viewModel in
            #expect(viewModel.connectionStatus == .connected)
            #expect(viewModel.statusMessage == nil)
            #expect(viewModel.connectingMessage == nil)
            #expect(!viewModel.hasSomethingToShow)
        }
    }

    @Test func aServerThatAnswersIsConnected() async throws {
        try await withViewModel { _, viewModel in
            await viewModel.start()

            #expect(viewModel.connectionStatus == .connected)
            #expect(viewModel.statusMessage == nil)
            #expect(viewModel.connectingMessage == nil)
            #expect(viewModel.hasSomethingToShow)
            #expect(!viewModel.isOutOfReach)
        }
    }

    /// The device classes' names come with the server's translations.
    @Test func theServersTranslationsNameTheDeviceClasses() async throws {
        try await withViewModel { _, viewModel in
            viewModel.context.update(
                hass: HomeAssistantSnapshot(),
                wording: DashboardWording(translations: [
                    "component.binary_sensor.entity_component.door.name": "Deur",
                ])
            )

            let entities = NativeHomeWords.current.registries.entities
            #expect(entities.deviceClassName("binary_sensor", "door") == "Deur")
        }
    }

    @Test func aServerNotReachedYetIsBeingReachedThenOutOfReach() async throws {
        try await withViewModel(installsAPI: false, lostDelay: .milliseconds(400)) { stub, viewModel in
            let started = Task { await viewModel.start() }
            let connecting = await waitUntil { viewModel.connectionStatus == .connecting }
            #expect(connecting)
            #expect(viewModel.connectingMessage == FrontendStrings.uiPanelConfigCloudAccountConnecting)
            #expect(viewModel.statusMessage == FrontendStrings.uiPanelConfigCloudAccountConnecting)
            // Nothing to put on screen yet: the launch screen stays up.
            #expect(!viewModel.hasSomethingToShow)

            let disconnected = await waitUntil { viewModel.connectionStatus == .disconnected }
            #expect(disconnected)
            #expect(viewModel.connectingMessage == nil)
            #expect(
                viewModel.statusMessage == L10n.NativeHome.Connection.disconnected(stub.server.info.name)
            )
            // Word that the server is out of reach is something to show.
            #expect(viewModel.hasSomethingToShow)

            stub.installAPI()
            await started.value
            #expect(viewModel.connectionStatus == .connected)
            #expect(viewModel.statusMessage == nil)
        }
    }

    @Test func aServerThatCannotBeReadIsOutOfReachUntilItIs() async throws {
        try await withViewModel { stub, viewModel in
            stub.failing = ["config/area_registry/list"]
            await viewModel.start()
            #expect(viewModel.isOutOfReach)
            #expect(viewModel.connectionStatus == .disconnected)
            #expect(viewModel.hasSomethingToShow)

            stub.failing = []
            await viewModel.reconnect()
            #expect(!viewModel.isOutOfReach)
            #expect(viewModel.connectionStatus == .connected)
            #expect(viewModel.dashboard != nil)
        }
    }

    @Test func withoutAConnectionReachingForTheServerLeavesItOutOfReach() async throws {
        try await withViewModel(installsAPI: false) { _, viewModel in
            await viewModel.reconnect()
            #expect(viewModel.isOutOfReach)
            #expect(viewModel.hasFailed)
        }
    }

    @Test func aConnectionThatDropsIsBeingReachedThenOutOfReachAndReadAgainOnceBack() async throws {
        try await withViewModel(lostDelay: .milliseconds(300)) { stub, viewModel in
            await viewModel.start()
            try #require(viewModel.connectionStatus == .connected)
            let reads = registryReads(stub)

            stub.connection.state = .disconnected(reason: .disconnected)
            NotificationCenter.default.post(
                name: HAConnectionState.didTransitionToStateNotification,
                object: stub.connection
            )
            let connecting = await waitUntil { viewModel.connectionStatus == .connecting }
            #expect(connecting)
            // What is drawn is what the server last said.
            #expect(viewModel.connectingMessage == L10n.NativeHome.Cache.connecting)
            let disconnected = await waitUntil { viewModel.connectionStatus == .disconnected }
            #expect(disconnected)
            #expect(viewModel.dashboard != nil)

            stub.connection.state = .ready(version: "1.0-stub")
            NotificationCenter.default.post(
                name: HAConnectionState.didTransitionToStateNotification,
                object: stub.connection
            )
            let connected = await waitUntil { viewModel.connectionStatus == .connected }
            #expect(connected)
            // What changed while it was away is read.
            let readAgain = await waitUntil { registryReads(stub) > reads }
            #expect(readAgain)
        }
    }

    @Test func aDropTooShortToBeSaidIsStillReadAgainAfter() async throws {
        try await withViewModel(waitingDelay: .seconds(60)) { stub, viewModel in
            await viewModel.start()
            try #require(viewModel.connectionStatus == .connected)
            let reads = registryReads(stub)

            for state in [HAConnectionState.disconnected(reason: .disconnected), .ready(version: "1.0-stub")] {
                stub.connection.state = state
                NotificationCenter.default.post(
                    name: HAConnectionState.didTransitionToStateNotification,
                    object: stub.connection
                )
                #expect(viewModel.connectionPhase == .ready)
            }

            let readAgain = await waitUntil { registryReads(stub) > reads }
            #expect(readAgain)
            #expect(viewModel.connectionStatus == .connected)
        }
    }

    @Test func aDashboardChangedWhileTheConnectionWasAwayIsReadAgain() async throws {
        try await withViewModel { stub, viewModel in
            await viewModel.start()
            await viewModel.loadDashboard(urlPath: "rooms")
            let drawn = try #require(viewModel.userDashboards["rooms"])

            // Without a connection there is no answer, which leaves what is drawn.
            stub.connection.state = .disconnected(reason: .disconnected)
            stub.dashboards["rooms"] = nil
            await viewModel.loadDashboard(urlPath: "rooms")
            #expect(viewModel.userDashboards["rooms"] == drawn)

            stub.dashboards["rooms"] = HAData(value: [
                "title": "Rooms",
                "views": [["title": "Only", "path": "only", "cards": [[String: Any]]()]],
            ])
            for state in [HAConnectionState.disconnected(reason: .disconnected), .ready(version: "1.0-stub")] {
                stub.connection.state = state
                NotificationCenter.default.post(
                    name: HAConnectionState.didTransitionToStateNotification,
                    object: stub.connection
                )
            }
            let readAgain = await waitUntil { viewModel.userDashboards["rooms"]?.views.count == 1 }
            #expect(readAgain)
        }
    }

    /// The answer that is under way when the connection comes back is from before the change.
    @Test func aDashboardBeingReadWhenTheConnectionComesBackIsReadOnceMore() async throws {
        try await withViewModel { stub, viewModel in
            await viewModel.start()
            await viewModel.loadDashboard(urlPath: "rooms")
            try #require((viewModel.userDashboards["rooms"]?.views.count ?? 0) > 1)

            stub.connection.heldCommands = [DashboardServerCommand.dashboardConfiguration.rawValue]
            let load = Task { await viewModel.loadDashboard(urlPath: "rooms") }
            // Nothing throws from here to the end of the read, so that it never outlives the test.
            let isUnderWay = await waitUntil { stub.connection.heldAnswers.count == 1 }
            #expect(isUnderWay)
            stub.dashboards["rooms"] = HAData(value: [
                "title": "Rooms",
                "views": [["title": "Only", "path": "only", "cards": [[String: Any]]()]],
            ])

            // The issues are asked for right after the dashboards.
            let issueReads = { stub.connection.sentCommands.filter { $0 == "repairs/list_issues" }.count }
            let before = issueReads()
            for state in [HAConnectionState.disconnected(reason: .disconnected), .ready(version: "1.0-stub")] {
                stub.connection.state = state
                NotificationCenter.default.post(
                    name: HAConnectionState.didTransitionToStateNotification,
                    object: stub.connection
                )
            }
            let isBack = await waitUntil { issueReads() > before }
            #expect(isBack)
            // The main actor runs its tasks in order: once this one has run, the dashboard's, which was
            // queued before the issues were asked for, waits for the read under way.
            await Task { @MainActor in }.value
            stub.connection.releaseAnswers()
            await load.value

            let readAgain = await waitUntil { viewModel.userDashboards["rooms"]?.views.count == 1 }
            #expect(readAgain)
        }
    }

    @Test func aServerThatIsStillStartingDoesNotKeepPagesNobodyShows() async throws {
        let previousIcons = Current.entityComponentIcons
        Current.entityComponentIcons = { NativeHomeIconsStub() }
        defer { Current.entityComponentIcons = previousIcons }
        let stub = NativeHomeServerStub()
        stub.replies["get_config"] = config(state: "NOT_RUNNING")
        defer { NativeHomeCache.remove(serverId: stub.server.identifier.rawValue) }

        weak var released: NativeHomeViewModel?
        do {
            let viewModel = NativeHomeViewModel(server: stub.server)
            released = viewModel
            await viewModel.start()
            let subscribed = await waitUntil {
                stub.connection.subscribedCommands.contains("subscribe_bootstrap_progress")
            }
            try #require(subscribed)
            stub.connection.emit(
                HAData(value: ["phase": "setup", "elapsed": 1, "active": [String: Double]()]),
                to: "subscribe_bootstrap_progress"
            )
            let told = await waitUntil { viewModel.startup.progress != nil }
            #expect(told)
        }

        // The stream is still open: the server has not said it runs.
        let gone = await waitUntil { released == nil }
        #expect(gone)
    }

    @Test func switchedOffNothingIsSaidAnyMore() async throws {
        try await withViewModel { stub, viewModel in
            stub.failing = ["config/area_registry/list"]
            await viewModel.start()
            try #require(viewModel.connectionStatus == .disconnected)

            viewModel.stop()
            #expect(!viewModel.isOutOfReach)
            #expect(viewModel.connectionStatus == .connected)
        }
    }

    @Test func aServerStillStartingHasItsHomeDrawnAndSaysWhenItHasStarted() async throws {
        try await withViewModel { stub, viewModel in
            stub.replies["get_config"] = config(state: "NOT_RUNNING")

            await viewModel.start()
            #expect(viewModel.isServerStarting)
            // The home is drawn from what the server has loaded so far, not swapped for a note.
            #expect((viewModel.dashboard?.views.count ?? 0) > 1)
            #expect(viewModel.connectionStatus == .connected)

            // The server says its configuration changed when it has finished starting.
            stub.replies["get_config"] = config(state: "RUNNING")
            stub.connection.emit(
                HAData(value: [
                    "event_type": NativeHomeServerEvent.coreConfigUpdated.rawValue,
                    "data": [String: Any](),
                    "origin": "LOCAL",
                    "time_fired": "2026-12-21T10:00:00.000000+00:00",
                    "context": ["id": "event-context"],
                ]),
                to: "subscribe_events",
                where: { $0["event_type"] as? String == NativeHomeServerEvent.coreConfigUpdated.rawValue }
            )
            let started = await waitUntil { !viewModel.isServerStarting }
            #expect(started)

            viewModel.stop()
            #expect(!viewModel.isServerStarting)
        }
    }

    @Test func whatIsDrawnStaysWhileTheServerStartsAgain() async throws {
        try await withViewModel { stub, viewModel in
            await viewModel.start()
            let drawn = try #require(viewModel.dashboard)
            let reads = registryReads(stub)

            // The server restarts: it answers, with only part of the home loaded so far.
            stub.replies["get_config"] = config(state: "NOT_RUNNING")
            stub.replies["config/area_registry/list"] = HAData(value: [[String: Any]]())
            await viewModel.reload()
            #expect(registryReads(stub) > reads)
            #expect(viewModel.isServerStarting)
            #expect(viewModel.dashboard == drawn)

            // Started, the home is drawn from all of it.
            stub.replies["get_config"] = config(state: "RUNNING")
            await viewModel.reload()
            #expect(!viewModel.isServerStarting)
            #expect(viewModel.dashboard != drawn)
        }
    }

    @Test func aStartupIsFollowedStepByStepAndSaidToHaveEndedWithWhatFailed() async throws {
        try await withViewModel { stub, viewModel in
            stub.replies["get_config"] = config(state: "NOT_RUNNING")
            await viewModel.start()
            #expect(viewModel.coreState == .notRunning)
            #expect(viewModel.startup.notice == .starting)
            // The user of the stub administers the server: the details are offered.
            #expect(viewModel.startup.offersDetails)
            let subscribed = await waitUntil {
                stub.connection.subscribedCommands.contains("subscribe_bootstrap_progress")
            }
            try #require(subscribed)

            stub.connection.emit(
                HAData(value: [
                    "phase": "setup",
                    "elapsed": 12.5,
                    "integrations": ["total": 3, "done": 1, "failed": [String]()],
                    "active": ["shelly": 4.2],
                ]),
                to: "subscribe_bootstrap_progress"
            )
            let told = await waitUntil { viewModel.startup.progress?.done == 1 }
            #expect(told)
            #expect(viewModel.startup.progress?.phase == .setup)

            // The details open over the notice, which makes way for them.
            viewModel.isShowingStartupDetails = true
            #expect(viewModel.startup.notice == nil)
            viewModel.isShowingStartupDetails = false
            #expect(viewModel.startup.notice == .starting)

            // The server's last word: it runs, and one integration failed.
            stub.replies["get_config"] = config(state: "RUNNING")
            stub.connection.emit(
                HAData(value: [
                    "phase": "running",
                    "elapsed": 30,
                    "integrations": ["total": 3, "done": 3, "failed": ["shelly"]],
                    "active": [String: Double](),
                ]),
                to: "subscribe_bootstrap_progress"
            )
            let started = await waitUntil { viewModel.startup.notice == .started(issues: 1) }
            #expect(started)
            #expect(viewModel.coreState == .running)
            let drawn = await waitUntil { !viewModel.isServerStarting }
            #expect(drawn)

            viewModel.stop()
            #expect(viewModel.startup.notice == nil)
            #expect(!viewModel.isShowingStartupDetails)
        }
    }

    @Test func aServerThatTellsNothingOfItsStartupIsFollowedByItsStateAndTheWordItEndedGoesByItself() async throws {
        try await withViewModel { stub, viewModel in
            stub.connection.refusedSubscriptions = ["subscribe_bootstrap_progress"]
            stub.replies["get_config"] = config(state: "NOT_RUNNING")
            await viewModel.start()
            #expect(viewModel.startup.notice == .starting)
            let asked = await waitUntil {
                stub.connection.subscribedCommands.contains("subscribe_bootstrap_progress")
            }
            #expect(asked)

            // No last word on the startup will come: that the server runs is enough.
            stub.replies["get_config"] = config(state: "RUNNING")
            await viewModel.reload()
            let started = await waitUntil { viewModel.startup.notice == .started(issues: 0) }
            #expect(started)
            #expect(viewModel.startup.progress == nil)
            let gone = await waitUntil(timeout: 20) { viewModel.startup.notice == nil }
            #expect(gone)
        }
    }

    @Test func whatTheServerHasNotLoadedYetKeepsItsStateWhileItStarts() async throws {
        try await withViewModel { stub, viewModel in
            await viewModel.start()
            stub.sendStates()
            let sent = await waitUntil { viewModel.context.states.all.count == 3 }
            try #require(sent)

            // The server restarts, and its first states are of what it has loaded so far.
            stub.replies["get_config"] = config(state: "NOT_RUNNING")
            await viewModel.reload()
            try #require(viewModel.isServerStarting)
            stub.sendStates(["sensor.temperature": ["s": "21.5", "a": [String: Any](), "c": "c3", "lc": 1_700_000_000]])
            let updated = await waitUntil {
                viewModel.context.states.all.first { $0.entityId == "sensor.temperature" }?.state == "21.5"
            }
            #expect(updated)
            #expect(viewModel.context.states.all.count == 3)
            stub.connection.emit(HAData(value: ["r": ["camera.door", "light.kitchen"]]), to: "subscribe_entities")
            stub.sendStates(["sensor.temperature": ["s": "22", "a": [String: Any](), "c": "c4", "lc": 1_700_000_001.0]])
            let changed = await waitUntil {
                viewModel.context.states.all.first { $0.entityId == "sensor.temperature" }?.state == "22"
            }
            #expect(changed)
            #expect(viewModel.context.states.all.count == 3)

            // Started, what it did not send is gone.
            stub.replies["get_config"] = config(state: "RUNNING")
            await viewModel.reload()
            #expect(viewModel.context.states.all.map(\.entityId) == ["sensor.temperature"])
        }
    }

    @Test func theStartupsDetailsFollowTheServerThroughTheViewModel() async throws {
        try await withViewModel { stub, viewModel in
            stub.connection.refusedSubscriptions = ["subscribe_bootstrap_progress"]
            var messages = 0
            for await _ in viewModel.bootstrapProgress() {
                messages += 1
            }
            #expect(messages == 0)
            #expect(stub.connection.subscribedCommands.contains("subscribe_bootstrap_progress"))
        }
    }

    // MARK: - Helpers

    private func config(state: String) -> HAData {
        HAData(value: [
            "components": ["conversation", "lovelace", "light", "camera", "sensor"],
            "state": state,
            "recovery_mode": false,
            "time_zone": "UTC",
        ])
    }

    private func registryReads(_ stub: NativeHomeServerStub) -> Int {
        stub.connection.sentCommands.filter { $0 == "config/area_registry/list" }.count
    }

    private func withViewModel(
        installsAPI: Bool = true,
        waitingDelay: Duration = .milliseconds(20),
        lostDelay: Duration = .seconds(60),
        _ body: (NativeHomeServerStub, NativeHomeViewModel) async throws -> Void
    ) async throws {
        let previousIcons = Current.entityComponentIcons
        Current.entityComponentIcons = { NativeHomeIconsStub() }
        defer { Current.entityComponentIcons = previousIcons }
        let stub = NativeHomeServerStub(installsAPI: installsAPI)
        let viewModel = NativeHomeViewModel(
            server: stub.server,
            connectionMonitor: NativeHomeConnectionMonitor(waitingDelay: waitingDelay, lostDelay: lostDelay)
        )
        defer {
            viewModel.stop()
            NativeHomeCache.remove(serverId: stub.server.identifier.rawValue)
        }
        try await body(stub, viewModel)
    }

    /// Polls `condition` while the main actor keeps turning, up to `timeout` seconds.
    private func waitUntil(timeout: TimeInterval = 10, _ condition: () -> Bool) async -> Bool {
        let deadline = Date().addingTimeInterval(timeout)
        while !condition() {
            if Date() > deadline {
                return false
            }
            try? await Task.sleep(for: .milliseconds(20))
        }
        return true
    }
}
