import Combine
import Foundation
import HAKit
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import Testing

/// The native home follows a server: it reads what the home dashboard is generated from, keeps it
/// in step with the server's events, reads the user's own dashboards, and hands each tap to whoever
/// carries it out.
///
/// `.sharedState`: installs a server in `Current`, swaps `Current.entityComponentIcons`, writes the
/// native home's cache file and the App Labs table, and the view model follows `NativeHomeState`.
@Suite(.sharedState)
@MainActor
struct NativeHomeViewModelTests {
    // MARK: - Following the server

    @Test func startingReadsTheHomeAndFollowsTheServer() async throws {
        try await withViewModel { stub, viewModel in
            await viewModel.start()

            let dashboard = try #require(viewModel.dashboard)
            #expect(!dashboard.views.isEmpty)
            #expect(!viewModel.hasFailed)
            #expect(!viewModel.isShowingCachedData)
            #expect(viewModel.statusMessage == nil)
            #expect(viewModel.knowsThePages)
            #expect(viewModel.hasDashboard)
            #expect(viewModel.overviewViewId == dashboard.views.first?.id)
            #expect(viewModel.rootView != nil)
            #expect(viewModel.hasAssist)
            #expect(viewModel.dashboardModes == [
                "lovelace": "storage", "rooms": "storage", "files": "yaml", "strategic": "storage",
            ])
            #expect(viewModel.dashboardTitle(urlPath: "rooms") == "Rooms")
            // An admin is told about the repairs that were not set aside, and follows the devices
            // waiting to be set up.
            #expect(viewModel.context.repairsCount == 1)
            #expect(viewModel.context.discoveredDevicesCount == 0)
            let subscribed = stub.connection.subscribedCommands
            #expect(subscribed.contains("subscribe_entities"))
            #expect(subscribed.filter { $0 == "subscribe_events" }.count == NativeHomeServerEvent.allCases.count)
            #expect(
                subscribed.filter { $0 == "frontend/subscribe_system_data" }.count
                    == FrontendSystemDataKey.allCases.count
            )
            #expect(subscribed.contains("config_entries/flow/subscribe"))

            // Starting again while following changes nothing.
            let sent = stub.connection.sent.count
            await viewModel.start()
            #expect(stub.connection.sent.count == sent)

            // Reading the home again does not follow the devices waiting to be set up twice.
            await viewModel.reload()
            #expect(stub.connection.subscribedCommands.filter { $0 == "config_entries/flow/subscribe" }.count == 1)

            viewModel.stop()
            // Everything but the states, which HAKit keeps following for whoever else reads them.
            let cancelled = await waitUntil { stub.connection.cancelled >= subscribed.count - 1 }
            #expect(cancelled)
            #expect(viewModel.context.discoveredDevicesCount == nil)
            #expect(viewModel.discoveredFlows.isEmpty)

            // Switched back on, what was read stays on screen while the server is followed again.
            let following = stub.connection.subscribedCommands.count
            await viewModel.start()
            #expect(viewModel.dashboard != nil)
            #expect(!viewModel.isShowingCachedData)
            #expect(stub.connection.subscribedCommands.count > following)
        }
    }

    @Test func theStatesAreFollowedAndAnEntityAppearingRegeneratesTheHome() async throws {
        try await withViewModel { stub, viewModel in
            await viewModel.start()
            var generated = 0
            let observation = viewModel.$dashboard.dropFirst().sink { _ in generated += 1 }

            #expect(stub.sendStates() == 1)
            let received = await waitUntil { viewModel.context.states.all.count == 3 }
            #expect(received)
            #expect(viewModel.context.states.state("light.kitchen") == "on")
            // The entities appearing is a change of what the home lists: it is generated again.
            let regenerated = await waitUntil { generated > 0 }
            #expect(regenerated)

            // The same entities again change no state of what the home lists.
            generated = 0
            stub.sendStates()
            let regeneratedAgain = await waitUntil(timeout: 0.5) { generated > 0 }
            #expect(!regeneratedAgain)
            withExtendedLifetime(observation) {}
            viewModel.stop()
        }
    }

    @Test func withoutAConnectionTheHomeWaitsForOne() async throws {
        try await withViewModel(installsAPI: false) { stub, viewModel in
            await viewModel.reload()
            #expect(viewModel.hasFailed)

            let started = Task { await viewModel.start() }
            try await Task.sleep(for: .milliseconds(200))
            #expect(viewModel.dashboard == nil)
            stub.installAPI()
            await started.value
            #expect(viewModel.dashboard != nil)
            #expect(!viewModel.hasFailed)
            viewModel.stop()
        }
    }

    @Test func cancelledWhileWaitingForAConnectionItCanStartAgain() async throws {
        try await withViewModel(installsAPI: false) { stub, viewModel in
            let started = Task { await viewModel.start() }
            try await Task.sleep(for: .milliseconds(100))
            started.cancel()
            await started.value

            stub.installAPI()
            await viewModel.start()
            #expect(viewModel.dashboard != nil)
            viewModel.stop()
        }
    }

    @Test func switchedOffWhileWaitingForAConnectionNothingIsFollowed() async throws {
        try await withViewModel(installsAPI: false) { stub, viewModel in
            let started = Task { await viewModel.start() }
            try await Task.sleep(for: .milliseconds(100))
            viewModel.stop()
            stub.installAPI()
            await started.value
            #expect(stub.connection.subscribedCommands.isEmpty)
            #expect(viewModel.dashboard == nil)
        }
    }

    @Test func withoutAreasAndEntitiesTheHomeHasFailedAndIsAskedForAgain() async throws {
        try await withViewModel { stub, viewModel in
            stub.failing = ["config/area_registry/list"]
            await viewModel.start()
            #expect(viewModel.hasFailed)
            #expect(viewModel.dashboard == nil)

            // The server answers the next time it is asked.
            stub.failing = []
            let recovered = await waitUntil(timeout: 15) { viewModel.dashboard != nil }
            #expect(recovered)
            #expect(!viewModel.hasFailed)
            viewModel.stop()
        }
    }

    @Test func aUserWhoIsNotAnAdminIsNotToldAboutRepairs() async throws {
        try await withViewModel { stub, viewModel in
            stub.replies["auth/current_user"] = HAData(value: ["id": "user-2", "name": "Bob", "is_admin": false])
            await viewModel.start()
            #expect(viewModel.dashboard != nil)
            #expect(viewModel.context.repairsCount == nil)
            #expect(viewModel.context.discoveredDevicesCount == nil)
            #expect(!stub.connection.subscribedCommands.contains("config_entries/flow/subscribe"))
            #expect(viewModel.editTitle(forViewPath: NativeHomePath.overview) == nil)
            #expect(!viewModel.canEditDashboard(urlPath: "rooms"))
            viewModel.stop()
        }
    }

    // MARK: - The server's events

    @Test func aRegistryChangeReadsTheHomeAgain() async throws {
        try await withViewModel { stub, viewModel in
            await viewModel.start()
            let areas = stub.connection.sentCommands.filter { $0 == "config/area_registry/list" }.count

            stub.replies["config/area_registry/list"] = HAData(value: [
                ["area_id": "kitchen", "name": "Kitchen", "floor_id": "ground"],
                ["area_id": "garden", "name": "Garden"],
            ])
            #expect(emit(event: .areaRegistryUpdated, on: stub) == 1)
            let readAgain = await waitUntil {
                stub.connection.sentCommands.filter { $0 == "config/area_registry/list" }.count > areas
            }
            #expect(readAgain)
            viewModel.stop()
        }
    }

    @Test func aDashboardChangeReadsTheUsersDashboardsAgain() async throws {
        try await withViewModel { stub, viewModel in
            await viewModel.start()
            await viewModel.loadDashboard(urlPath: "rooms")
            #expect(viewModel.userDashboards["rooms"]?.views.count == 3)

            stub.dashboards["rooms"] = HAData(value: [
                "title": "Rooms",
                "views": [["title": "Only", "path": "only", "cards": [[String: Any]]()]],
            ])
            emit(event: .dashboardUpdated, on: stub)
            let readAgain = await waitUntil { viewModel.userDashboards["rooms"]?.views.count == 1 }
            #expect(readAgain)
            viewModel.stop()
        }
    }

    /// One the frontend generated by itself, which someone then took control of on another device.
    @Test func aDashboardThatCouldNotBeDrawnIsOnceItCan() async throws {
        try await withViewModel { stub, viewModel in
            await viewModel.start()
            await viewModel.loadDashboard(urlPath: "strategic")
            try #require(!viewModel.isDashboardLoaded(urlPath: "strategic"))

            stub.dashboards["strategic"] = HAData(value: [
                "views": [["title": "Only", "path": "only", "cards": [[String: Any]]()]],
            ])
            emit(event: .dashboardUpdated, on: stub)
            let isDrawn = await waitUntil { viewModel.isDashboardLoaded(urlPath: "strategic") }
            #expect(isDrawn)
            viewModel.stop()
        }
    }

    @Test func aRepairsChangeCountsThemAgain() async throws {
        try await withViewModel { stub, viewModel in
            await viewModel.start()
            #expect(viewModel.context.repairsCount == 1)

            stub.replies["repairs/list_issues"] = HAData(value: [
                "issues": [["issue_id": "a", "ignored": false], ["issue_id": "c", "ignored": false]],
            ])
            emit(event: .repairsUpdated, on: stub)
            let counted = await waitUntil { viewModel.context.repairsCount == 2 }
            #expect(counted)
            viewModel.stop()
        }
    }

    @Test func aChangeToTheUsersSavedSettingsRegeneratesTheHome() async throws {
        try await withViewModel { stub, viewModel in
            await viewModel.start()
            let before = try #require(viewModel.dashboard)

            let reached = stub.connection.emit(
                HAData(value: ["value": ["favorite_entities": ["light.kitchen"]]]),
                to: "frontend/subscribe_system_data",
                where: { $0["key"] as? String == FrontendSystemDataKey.home.rawValue }
            )
            #expect(reached == 1)
            let regenerated = await waitUntil { viewModel.dashboard != before }
            #expect(regenerated)

            // The same settings again are no change.
            var generated = 0
            let observation = viewModel.$dashboard.dropFirst().sink { _ in generated += 1 }
            stub.connection.emit(
                HAData(value: ["value": ["favorite_entities": ["light.kitchen"]]]),
                to: "frontend/subscribe_system_data",
                where: { $0["key"] as? String == FrontendSystemDataKey.home.rawValue }
            )
            let regeneratedAgain = await waitUntil(timeout: 0.5) { generated > 0 }
            #expect(!regeneratedAgain)
            withExtendedLifetime(observation) {}
            viewModel.stop()
        }
    }

    @Test func theDevicesWaitingToBeSetUpAreCounted() async throws {
        try await withViewModel { stub, viewModel in
            await viewModel.start()

            stub.connection.emit(HAData(value: [
                ["flow_id": "f1", "flow": ["flow_id": "f1", "handler": "hue", "context": ["source": "zeroconf"]]],
                ["flow_id": "f2", "flow": ["flow_id": "f2", "handler": "cast", "context": ["source": "zeroconf"]]],
                ["flow": ["handler": "nameless"]],
            ]), to: "config_entries/flow/subscribe")
            let counted = await waitUntil { viewModel.context.discoveredDevicesCount == 2 }
            #expect(counted)

            stub.connection.emit(
                HAData(value: [["flow_id": "f2", "type": "removed"]]),
                to: "config_entries/flow/subscribe"
            )
            let removed = await waitUntil { viewModel.context.discoveredDevicesCount == 1 }
            #expect(removed)
            #expect(Array(viewModel.discoveredFlows.keys) == ["f1"])
            viewModel.stop()
        }
    }

    // MARK: - Icons and theme

    @Test func theServersIconsAreUsedAndNewOnesRegenerateTheHome() async throws {
        let stored: EntityComponentIconsMap = ["light": ["_": EntityComponentIcon(
            defaultIcon: "mdi:lightbulb",
            state: nil,
            range: nil
        )]]
        let fetched: EntityComponentIconsMap = ["light": ["_": EntityComponentIcon(
            defaultIcon: "mdi:lamp",
            state: ["off": "mdi:lamp-outline"],
            range: nil
        )]]
        let icons = NativeHomeIconsStub(stored: stored, fetched: fetched)
        try await withViewModel(icons: icons) { _, viewModel in
            await viewModel.start()
            let asked = await waitUntil { icons.fetches == 1 }
            #expect(asked)
            viewModel.stop()
        }
    }

    @Test func theUsersThemeIsTheOneDrawnIn() async throws {
        try await withViewModel { stub, viewModel in
            stub.replies["frontend/get_themes"] = HAData(value: [
                "default_theme": "default",
                "themes": ["Ocean": ["primary-color": "#0077be", "modes": ["dark": ["primary-color": "#003b5f"]]]],
            ])
            stub.replies["frontend/get_user_data"] = HAData(value: ["value": ["theme": "Ocean", "dark": true]])
            await viewModel.start()
            #expect(viewModel.themePalette != nil)
            #expect(viewModel.themeColorScheme == .dark)
            viewModel.stop()
        }
    }

    // MARK: - The user's own dashboards

    @Test func aDashboardWrittenOutCardByCardIsDrawn() async throws {
        try await withViewModel { _, viewModel in
            await viewModel.start()
            #expect(!viewModel.isDashboardLoaded(urlPath: "rooms"))

            // Two callers at once share one read.
            async let first: Void = viewModel.loadDashboard(urlPath: "rooms")
            async let second: Void = viewModel.loadDashboard(urlPath: "rooms")
            _ = await (first, second)

            #expect(viewModel.isDashboardLoaded(urlPath: "rooms"))
            #expect(viewModel.answeredDashboards.contains("rooms"))
            #expect(viewModel.userView(urlPath: "rooms", viewPath: nil)?.path == "main")
            #expect(viewModel.userView(urlPath: "rooms", viewPath: "second")?.path == "second")
            #expect(viewModel.userView(urlPath: "rooms", viewPath: "nowhere") == nil)
            #expect(viewModel.userView(urlPath: "files", viewPath: nil) == nil)
            #expect(viewModel.canEditDashboard(urlPath: "rooms"))
            #expect(!viewModel.canEditDashboard(urlPath: "files"))
            viewModel.stop()
        }
    }

    @Test func aDashboardWithNoNativeVersionIsAnsweredButNotDrawn() async throws {
        try await withViewModel { _, viewModel in
            await viewModel.start()
            await viewModel.loadDashboard(urlPath: "strategic")
            await viewModel.loadDashboard(urlPath: "missing")

            #expect(viewModel.answeredDashboards.isSuperset(of: ["strategic", "missing"]))
            #expect(!viewModel.isDashboardLoaded(urlPath: "strategic"))
            #expect(!viewModel.isDashboardLoaded(urlPath: "missing"))
            viewModel.stop()
        }
    }

    @Test func aDashboardAskedForBeforeTheServerCanBeIsReadOnceItCan() async throws {
        try await withViewModel(installsAPI: false) { stub, viewModel in
            await viewModel.loadDashboard(urlPath: "rooms")
            #expect(!viewModel.isDashboardLoaded(urlPath: "rooms"))

            stub.installAPI()
            await viewModel.start()
            let read = await waitUntil { viewModel.isDashboardLoaded(urlPath: "rooms") }
            #expect(read)
            viewModel.stop()
        }
    }

    // MARK: - What is kept for the next launch

    @Test func whatWasSavedIsDrawnUntilTheServerAnswers() async throws {
        try await withViewModel(installsAPI: false) { stub, viewModel in
            let light = try HAEntity(
                entityId: "light.kitchen",
                state: "on",
                lastChanged: Date(timeIntervalSince1970: 10),
                lastUpdated: Date(timeIntervalSince1970: 20),
                attributes: ["friendly_name": "Kitchen light"],
                context: .init(id: "c1", userId: nil, parentId: nil)
            )
            NativeHomeCache(
                responses: savedResponses,
                dashboards: [
                    "rooms": ["views": [["title": "Main", "path": "main", "cards": [
                        ["type": "markdown", "content": "Saved"],
                    ]]]],
                ],
                entities: [light]
            ).save(serverId: stub.server.identifier.rawValue)

            let started = Task { await viewModel.start() }
            let restored = await waitUntil { viewModel.dashboard != nil }
            #expect(restored)
            #expect(viewModel.isShowingCachedData)
            #expect(viewModel.statusMessage == L10n.NativeHome.Cache.connecting)
            #expect(viewModel.isDashboardLoaded(urlPath: "rooms"))
            #expect(viewModel.context.states.all.count == 1)

            stub.installAPI()
            await started.value
            #expect(!viewModel.isShowingCachedData)
            // The dashboards drawn from last time are read again now that the server answers.
            let reread = await waitUntil { viewModel.userDashboards["rooms"]?.views.count == 3 }
            #expect(reread)
            viewModel.stop()
        }
    }

    @Test func aDashboardTheServerDoesNotAnswerForStaysAsSaved() async throws {
        try await withViewModel(installsAPI: false) { stub, viewModel in
            NativeHomeCache(
                responses: savedResponses,
                dashboards: ["rooms": ["views": [["title": "Main", "path": "main", "cards": []]]]],
                entities: []
            ).save(serverId: stub.server.identifier.rawValue)
            let started = Task { await viewModel.start() }
            let restored = await waitUntil { viewModel.isShowingCachedData }
            try #require(restored)

            // Reached, but not answering about the dashboard yet.
            stub.failing = ["lovelace/config", "config/area_registry/list"]
            stub.installAPI()
            await viewModel.loadDashboard(urlPath: "rooms")
            #expect(viewModel.isDashboardLoaded(urlPath: "rooms"))
            #expect(!viewModel.answeredDashboards.contains("rooms"))
            viewModel.stop()
            await started.value
        }
    }

    @Test func whatIsReadIsSavedWhileTheNativeHomeIsOn() async throws {
        let wasEnabled = NativeHomeState.shared.isEnabled
        let wasVisible = Current.appLabs.isEnabled(featureId: AppLabsFeature.nativeHomeVisibilityId)
        // The flags are kept in the tests' database, so a run that leaves them on breaks the next one.
        defer {
            Current.appLabs.setEnabled(wasEnabled, featureId: AppLabsFeature.nativeHome.rawValue)
            Current.appLabs.setEnabled(wasVisible, featureId: AppLabsFeature.nativeHomeVisibilityId)
        }
        Current.appLabs.setEnabled(true, featureId: AppLabsFeature.nativeHomeVisibilityId)
        Current.appLabs.setEnabled(true, featureId: AppLabsFeature.nativeHome.rawValue)
        let enabled = await waitUntil { NativeHomeState.shared.isEnabled }
        try #require(enabled)

        try await withViewModel { stub, viewModel in
            let serverId = stub.server.identifier.rawValue
            await viewModel.start()
            await viewModel.loadDashboard(urlPath: "rooms")
            let saved = await waitUntil(timeout: 15) { NativeHomeCache.load(serverId: serverId) != nil }
            #expect(saved)
            #expect(NativeHomeCache.load(serverId: serverId)?.dashboards["rooms"] != nil)

            viewModel.stop()
            #expect(NativeHomeCache.load(serverId: serverId) == nil)
        }
        Current.appLabs.setEnabled(wasEnabled, featureId: AppLabsFeature.nativeHome.rawValue)
        let disabled = await waitUntil { NativeHomeState.shared.isEnabled == wasEnabled }
        #expect(disabled)
    }

    // MARK: - What the menus offer

    @Test func theViewsOfTheHomeAreNamedAndEditedByAnAdmin() async throws {
        try await withViewModel { _, viewModel in
            await viewModel.start()

            #expect(viewModel.title(forViewPath: "light") == FrontendStrings.uiPanelLovelaceStrategyLightLights)
            #expect(
                viewModel.title(forViewPath: "climate") == FrontendStrings.panelClimate
            )
            #expect(
                viewModel.title(forViewPath: "security") == FrontendStrings.panelSecurity
            )
            #expect(
                viewModel.title(forViewPath: "maintenance") == FrontendStrings.panelMaintenance
            )
            #expect(viewModel.title(forViewPath: "areas-kitchen") == nil)

            #expect(
                viewModel.editTitle(forViewPath: NativeHomePath.overview) == FrontendStrings
                    .uiPanelLovelaceMenuEditOverview
            )
            let first = try #require(viewModel.dashboard?.views.first?.id)
            #expect(viewModel.editTitle(forViewPath: first) == FrontendStrings.uiPanelLovelaceMenuEditOverview)
            #expect(viewModel.editTitle(forViewPath: "areas-kitchen") == FrontendStrings.uiPanelLovelaceMenuEditArea)
            #expect(viewModel.editTitle(forViewPath: "light") == nil)

            viewModel.edit(viewPath: NativeHomePath.overview)
            #expect(viewModel.router.isEditingHome)

            #expect(viewModel.hasView(atPath: first))
            #expect(viewModel.view(atPath: first) != nil)
            #expect(!viewModel.hasView(atPath: "nowhere"))
            viewModel.stop()
        }
    }

    @Test func anAddressIsLocatedOnTheHomeOrAUsersDashboard() async throws {
        try await withViewModel { _, viewModel in
            await viewModel.start()

            #expect(viewModel.location(forAddress: nil) == nil)
            #expect(viewModel.location(forAddress: "/home") == .home(viewPath: NativeHomePath.overview))
            #expect(viewModel.location(forAddress: "/home/areas-kitchen") == .home(viewPath: "areas-kitchen"))
            #expect(
                viewModel.location(forAddress: "/rooms/second?edit=1#top")
                    == .dashboard(urlPath: "rooms", viewPath: "second")
            )
            #expect(viewModel.location(forAddress: "/rooms") == .dashboard(urlPath: "rooms", viewPath: nil))
            #expect(viewModel.location(forAddress: "/hacs") == nil)
            #expect(viewModel.location(forAddress: "/") == nil)
            viewModel.stop()
        }
    }

    @Test func assistIsShownOverWhateverIsUp() async throws {
        try await withViewModel { stub, viewModel in
            viewModel.router.moreInfo = DashboardMoreInfoTarget(entityId: "light.kitchen", sourceID: nil)
            viewModel.showAssist(pipelineId: "pipeline", startsListening: true, server: stub.server)
            #expect(viewModel.router.moreInfo == nil)
            let assist = try #require(viewModel.router.assist)
            #expect(assist.pipelineId == "pipeline")
            #expect(assist.startsListening)
            #expect(assist.serverIdentifier == stub.server.identifier)
            viewModel.stop()
        }
    }

    // MARK: - Taps

    @Test func aTapIsHandedToWhoeverCarriesItOut() async throws {
        try await withViewModel { stub, viewModel in
            await viewModel.start()
            stub.sendStates()
            let received = await waitUntil { viewModel.context.states.all.count == 3 }
            try #require(received)
            let perform = viewModel.context.perform

            perform(.moreInfo(entityId: "camera.door"))
            let camera = await waitUntil { viewModel.router.camera?.entityId == "camera.door" }
            #expect(camera)

            perform(.moreInfo(entityId: "light.kitchen"))
            let details = await waitUntil { viewModel.router.moreInfo?.entityId == "light.kitchen" }
            #expect(details)
            viewModel.router.moreInfo = nil

            perform(.moreInfo(entityId: "light.gone"))
            #expect(viewModel.router.unsupportedAction?.message == FrontendStrings.uiCardCommonEntityNotFound)

            perform(.assist)
            #expect(viewModel.router.assist != nil)

            perform(.unsupported(action: "fire-dom-event"))
            #expect(
                viewModel.router.unsupportedAction?.message
                    == L10n.NativeHome.Unsupported.action("fire-dom-event")
            )

            perform(.unsupportedFeature(type: "made-up"))
            #expect(viewModel.router.unsupportedAction?.message == L10n.NativeHome.Unsupported.cardFeature("made-up"))

            perform(.unavailable(.lockCode))
            #expect(
                viewModel.router.unsupportedAction?.message
                    == L10n.NativeHome.Unsupported.feature(DashboardUnavailableFeature.lockCode.name)
            )

            let confirmation = DashboardConfirmationRequest(
                action: .toggle,
                entityId: "light.kitchen",
                confirmation: HADashboardActionConfirmation(
                    text: "Sure?",
                    title: nil,
                    confirmText: nil,
                    dismissText: nil,
                    exemptedUserIds: []
                )
            )
            perform(.confirm(confirmation))
            #expect(viewModel.router.confirmation == confirmation)

            perform(.openURL("/hacs"))
            #expect(viewModel.router.unsupportedAction?.message == L10n.NativeHome.Unsupported.page("/hacs"))

            perform(.homePanel(["home_panel": ["type": "custom"]]))
            #expect(
                viewModel.router.unsupportedAction?.message
                    == L10n.NativeHome.Unsupported.action("fire-dom-event")
            )

            perform(.navigate(path: "/rooms/second", origin: .card))
            let pushed = await waitUntil { viewModel.router.path.last == "/rooms/second" }
            #expect(pushed)
            viewModel.stop()
        }
    }

    @Test func theHomesOwnCardsAskForTheSettingsPagesTheyLeadTo() async throws {
        try await withViewModel { _, viewModel in
            await viewModel.start()
            let perform = viewModel.context.perform

            // The integrations to add are a page the app draws: it opens over the page the app is on.
            perform(.homePanel(["home_panel": ["type": "add_integration"]]))
            #expect(
                (viewModel.router.areaSheet?.route ?? viewModel.router.path.last)
                    == NativeSettingsPage.registries(.addIntegration(domain: nil, brand: nil)).route
            )
            #expect(viewModel.router.unsupportedAction == nil)
            viewModel.router.dismissAll()

            // So is the device's page.
            perform(.homePanel(["home_panel": ["type": "assign_area", "device_id": "device-1"]]))
            let page = try #require(NativeSettingsPage(address: "/config/devices/device/device-1"))
            #expect(page == .registries(.device(deviceId: "device-1")))
            #expect((viewModel.router.areaSheet?.route ?? viewModel.router.path.last) == page.route)
            #expect(viewModel.router.unsupportedAction == nil)
            viewModel.router.dismissAll()

            // A zone made from where a person is: the details navigate to the zone editor's own
            // address, which opens the new zone's editor at that place.
            perform(.navigate(path: "/config/zone/new?latitude=52.1&longitude=4.3"))
            #expect(
                (viewModel.router.areaSheet?.route ?? viewModel.router.sheetPath.last ?? viewModel.router.path.last)
                    == NativeSettingsPage.registries(.newZoneAt(latitude: 52.1, longitude: 4.3)).route
            )
            #expect(viewModel.router.unsupportedAction == nil)
            viewModel.router.dismissAll()
            viewModel.stop()
        }
    }

    @Test func aTapThatActsIsSentToTheServer() async throws {
        try await withViewModel { stub, viewModel in
            await viewModel.start()
            stub.sendStates()
            let received = await waitUntil { viewModel.context.states.all.count == 3 }
            try #require(received)
            let before = stub.connection.sent.count

            viewModel.context.perform(.toggle(entityId: "light.kitchen"))
            viewModel.context.perform(.performAction(HADashboardServiceCall(
                domain: "light",
                service: "turn_on",
                target: ["entity_id": "light.kitchen"]
            )))
            let sent = await waitUntil { stub.connection.sent.count >= before + 2 }
            #expect(sent)
            viewModel.stop()
        }
    }

    @Test func whatTheAppCanAddAnEntityToIsListed() async throws {
        try await withViewModel { _, viewModel in
            let actions = await viewModel.context.loadAddToActions("light.kitchen")
            #expect(!actions.isEmpty)
            #expect(actions.allSatisfy { !$0.name.isEmpty })
            // An action the app no longer offers does nothing.
            viewModel.context.performAddToAction(
                DashboardAddToAction(id: "nothing", name: "Nothing", icon: "mdi:help"),
                "light.kitchen"
            )
            try await Task.sleep(for: .milliseconds(100))
            #expect(viewModel.router.unsupportedAction == nil)
            viewModel.stop()
        }
    }

    @Test func theCardsQuestionsGoToTheServer() async throws {
        try await withViewModel { stub, viewModel in
            stub.replies["history/history_during_period"] = HAData(value: [String: Any]())
            stub.replies["logbook/get_events"] = HAData(value: [[String: Any]]())
            let context = viewModel.context
            let previous = await context.loadPreviousState("light.kitchen", Date())
            #expect(previous == nil)
            let logbook = await context.loadLogbookContext("context-1", Date())
            #expect(logbook?.isEmpty == true)
            #expect(stub.connection.sentCommands.contains("history/history_during_period"))
            #expect(stub.connection.sentCommands.contains("logbook/get_events"))
            viewModel.stop()
        }
    }

    // MARK: - Helpers

    @discardableResult
    private func emit(event: NativeHomeServerEvent, on stub: NativeHomeServerStub) -> Int {
        stub.connection.emit(
            HAData(value: [
                "event_type": event.rawValue,
                "data": [String: Any](),
                "origin": "LOCAL",
                "time_fired": "2026-12-21T10:00:00.000000+00:00",
                "context": ["id": "event-context"],
            ]),
            to: "subscribe_events",
            where: { $0["event_type"] as? String == event.rawValue }
        )
    }

    /// What a launch that read the home saves of the server's answers.
    private var savedResponses: [String: HADashboardValue] {
        typealias Key = DashboardServerData.Key
        return [
            Key.config: ["components": ["conversation", "lovelace"], "state": "RUNNING"],
            Key.user: ["id": "user-1", "name": "Ann", "is_admin": true],
            Key.areas: [["area_id": "kitchen", "name": "Kitchen"]],
            Key.entities: ["entities": [["ei": "light.kitchen", "ai": "kitchen"]], "entity_categories": [:]],
            Key.panels: ["rooms": ["component_name": "lovelace", "title": "Rooms", "config": ["mode": "storage"]]],
        ]
    }

    private func withViewModel(
        installsAPI: Bool = true,
        icons: EntityComponentIconsProviderProtocol = NativeHomeIconsStub(),
        _ body: (NativeHomeServerStub, NativeHomeViewModel) async throws -> Void
    ) async throws {
        let previousIcons = Current.entityComponentIcons
        Current.entityComponentIcons = { icons }
        defer { Current.entityComponentIcons = previousIcons }
        let stub = NativeHomeServerStub(installsAPI: installsAPI)
        let viewModel = NativeHomeViewModel(server: stub.server)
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
