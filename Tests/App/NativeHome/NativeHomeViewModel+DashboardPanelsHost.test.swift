import Foundation
import HADashboardPanelsKit
import HADashboardUIKit
import HAKit
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import SwiftUI
import Testing

/// What the built-in pages ask of the native home: the server's pages by address, what it reads
/// and changes for them, the devices discovered and the repairs, and the user's dashboards.
///
/// `.isolatedEnvironment`: each test installs a stub server of its own in its own `Current`.
@Suite(.isolatedEnvironment)
@MainActor
struct NativeHomeViewModelDashboardPanelsHostTests {
    @Test func theBuiltInPagesAreFoundByTheirAddressWhenTheServerHasThem() async {
        let viewModel = await NativeHomeStubServer.install().loadedViewModel()

        #expect(viewModel.location(forAddress: "/energy") == .energy)
        #expect(viewModel.location(forAddress: "/map") == .map)
        #expect(viewModel.location(forAddress: "/todo?entity_id=todo.list") == .todo)
        #expect(viewModel.location(forAddress: "/calendar") == .calendar)
        #expect(viewModel.location(forAddress: "/media-browser/browser") == .mediaBrowser)
        #expect(viewModel.location(forAddress: "/profile/general") == .profile)
        #expect(viewModel.location(forAddress: "/history?entity_id=light.a") == .history)
        #expect(viewModel.location(forAddress: "/logbook") == .logbook)
        #expect(viewModel.location(forAddress: "/rooms/kitchen") == .dashboard(urlPath: "rooms", viewPath: "kitchen"))
        #expect(viewModel.location(forAddress: "/rooms") == .dashboard(urlPath: "rooms", viewPath: nil))
        #expect(viewModel.location(forAddress: "/nowhere") == nil)
        #expect(viewModel.location(forAddress: nil) == nil)
        #expect(viewModel.knowsThePages)
    }

    @Test func aPanelTheServerDoesNotHaveIsNotOneOfItsPages() async {
        let viewModel = await NativeHomeStubServer.install(
            reply: NativeHomeStubServer.homeReply(panels: [:])
        ).loadedViewModel()

        #expect(viewModel.location(forAddress: "/energy") == nil)
        #expect(viewModel.location(forAddress: "/history") == nil)
    }

    @Test func theMapDashboardIsDrawnAsTheMapAndADashboardCardByCard() async {
        let home = NativeHomeStubServer.homeReply()
        let stub = NativeHomeStubServer.install { request in
            guard request.type.command == "lovelace/config" else {
                return home(request)
            }
            if request.data["url_path"] as? String == "rooms" {
                return HAData(value: ["strategy": ["type": "map"]])
            }
            return HAData(value: ["views": [["title": "Kitchen", "path": "kitchen", "cards": [[String: Any]]()]]])
        }
        let viewModel = await stub.loadedViewModel()

        await viewModel.loadDashboard(urlPath: "rooms")
        #expect(viewModel.mapDashboards == ["rooms"])
        #expect(viewModel.answeredDashboards.contains("rooms"))
        #expect(viewModel.location(forAddress: "/rooms") == .map)
        #expect(!viewModel.isDashboardLoaded(urlPath: "rooms"))

        await viewModel.loadDashboard(urlPath: "lovelace")
        #expect(viewModel.isDashboardLoaded(urlPath: "lovelace"))
        #expect(viewModel.userView(urlPath: "lovelace", viewPath: nil) != nil)
    }

    @Test func aFieldThatPicksAPageReadsTheDashboardsViews() async {
        let home = NativeHomeStubServer.homeReply()
        let stub = NativeHomeStubServer.install { request in
            request.type.command == "lovelace/config"
                ? HAData(value: ["views": [["title": "Kitchen", "path": "kitchen"]]])
                : home(request)
        }
        let viewModel = await stub.loadedViewModel()

        let configuration = await viewModel.context.loadDashboardConfiguration("rooms")
        #expect(configuration?["views"]?.arrayValue?.first?["path"]?.stringValue == "kitchen")
        #expect(stub.sent("lovelace/config").last?.data["url_path"] as? String == "rooms")
    }

    @Test func aMapThatBecameADashboardIsNoLongerTheMap() async {
        let home = NativeHomeStubServer.homeReply()
        var isMap = true
        let stub = NativeHomeStubServer.install { request in
            guard request.type.command == "lovelace/config" else {
                return home(request)
            }
            return isMap
                ? HAData(value: ["strategy": ["type": "map"]])
                : HAData(value: ["views": [["title": "Rooms", "cards": [[String: Any]]()]]])
        }
        let viewModel = await stub.loadedViewModel()
        await viewModel.loadDashboard(urlPath: "rooms")
        #expect(viewModel.mapDashboards == ["rooms"])

        isMap = false
        await viewModel.loadDashboard(urlPath: "rooms")
        #expect(viewModel.mapDashboards.isEmpty)
        #expect(viewModel.isDashboardLoaded(urlPath: "rooms"))
    }

    @Test func aSavedDashboardIsReadAgainWhenTheServerSaysSo() async throws {
        let home = NativeHomeStubServer.homeReply()
        let stub = NativeHomeStubServer.install(
            reply: { request in
                request.type.command == "lovelace/config"
                    ? HAData(value: ["views": [["title": "Rooms", "cards": [[String: Any]]()]]])
                    : home(request)
            },
            subscriptions: { request in
                request.data["event_type"] as? String == NativeHomeServerEvent.dashboardUpdated.rawValue
                    ? (nil, [HAData(value: [
                        "event_type": "lovelace_updated",
                        "time_fired": "2026-12-21T10:00:00.000000+00:00",
                        "data": [String: Any](),
                        "origin": "LOCAL",
                        "context": ["id": "event"],
                    ])])
                    : (nil, [])
            }
        )
        let viewModel = NativeHomeViewModel(server: stub.server)
        await viewModel.loadDashboard(urlPath: "rooms")
        let before = stub.sent("lovelace/config").count
        #expect(before == 1)

        await viewModel.start()
        let readAgain = await waitUntil { stub.sent("lovelace/config").count > before }
        #expect(readAgain)
        viewModel.stop()
    }

    @Test func theDevicesDiscoveredAreListedNamedAndIgnored() async throws {
        let home = NativeHomeStubServer.homeReply()
        let stub = NativeHomeStubServer.install(
            reply: { request in
                switch request.type.command {
                case "config_entries/ignore_flow": HAData(value: [String: Any]())
                case "frontend/get_translations":
                    HAData(value: ["resources": ["component.hue.title": "Philips Hue"]])
                default: home(request)
                }
            },
            subscriptions: { request in
                guard request.type.command == "config_entries/flow/subscribe" else {
                    return (nil, [])
                }
                return (nil, [HAData(value: [
                    [
                        "type": "added",
                        "flow_id": "f1",
                        "flow": [
                            "flow_id": "f1",
                            "handler": "hue",
                            "context": ["source": "zeroconf", "unique_id": "bridge"],
                        ],
                    ],
                    [
                        "type": "added",
                        "flow_id": "f2",
                        "flow": ["flow_id": "f2", "handler": "hue", "context": ["source": "zeroconf"]],
                    ],
                    ["type": "removed", "flow_id": "f2"],
                    ["type": "added"],
                ])])
            }
        )
        let viewModel = await stub.loadedViewModel()
        let found = await waitUntil { viewModel.discoveredFlowIds == ["f1"] }
        #expect(found)
        #expect(viewModel.context.discoveredDevicesCount == 1)

        let page = await viewModel.discoveredDevices()
        let row = try #require(page.rows.first)
        #expect(row.integration == "Philips Hue")

        let error = await viewModel.ignore(row)
        #expect(error == nil)
        #expect(viewModel.discoveredFlowIds.isEmpty)
        #expect(viewModel.context.discoveredDevicesCount == 0)
        #expect(stub.sent("config_entries/ignore_flow").first?.data["flow_id"] as? String == "f1")
    }

    @Test func aDeviceThatCouldNotBeIgnoredStaysWithTheError() async throws {
        let stub = NativeHomeStubServer.install(subscriptions: { request in
            request.type.command == "config_entries/flow/subscribe"
                ? (nil, [HAData(value: [[
                    "type": "added",
                    "flow_id": "f1",
                    "flow": ["flow_id": "f1", "handler": "hue", "context": ["source": "zeroconf", "unique_id": "b"]],
                ]])])
                : (nil, [])
        })
        let viewModel = await stub.loadedViewModel()
        _ = await waitUntil { !viewModel.discoveredFlowIds.isEmpty }
        let row = try await #require(viewModel.discoveredDevices().rows.first)

        let error = await viewModel.ignore(row)

        #expect(error != nil)
        #expect(viewModel.discoveredFlowIds == ["f1"])
    }

    @Test func theRepairsAreListedCountedAndIgnored() async throws {
        let home = NativeHomeStubServer.homeReply()
        var ignored = false
        let stub = NativeHomeStubServer.install { request in
            switch request.type.command {
            case "repairs/list_issues":
                HAData(value: ["issues": [[
                    "domain": "hue",
                    "issue_id": "old_bridge",
                    "severity": "warning",
                    "ignored": ignored,
                    "is_fixable": false,
                ]]])
            case "repairs/ignore_issue":
                HAData(value: [String: Any]())
            default:
                home(request)
            }
        }
        let viewModel = await stub.loadedViewModel()
        #expect(viewModel.context.repairsCount == 1)

        let page = try await #require(viewModel.repairs())
        let issue = try #require(page.issues.first)
        #expect(issue.issueId == "old_bridge")

        ignored = true
        let error = await viewModel.setIgnored(true, issue: issue)
        #expect(error == nil)
        #expect(viewModel.context.repairsCount == 0)
        #expect(stub.sent("repairs/ignore_issue").first?.data["ignore"] as? Bool == true)
    }

    @Test func whatThePagesReadGoesToTheServer() async throws {
        let stub = NativeHomeStubServer.install()
        let viewModel = await stub.loadedViewModel()
        let interval = DateInterval(start: Date(timeIntervalSince1970: 0), duration: 3600)

        #expect(viewModel.serverClient.server.identifier == stub.server.identifier)
        #expect(viewModel.storageKey == stub.server.identifier.rawValue)
        #expect(viewModel.currency == "EUR")
        #expect(viewModel.energyPreferences == EnergyDashboardPreferences())
        _ = await viewModel.energyChanges(of: ["sensor.energy"], in: interval, period: .day)
        _ = await viewModel.energyChanges(
            of: ["sensor.energy"],
            in: EnergyDateRange(start: interval.start, end: interval.end),
            period: .day
        )
        _ = await viewModel.energyInfo()
        _ = await viewModel.statisticsMetadata(of: ["sensor.energy"])
        await #expect(viewModel.history(of: ["light.a"], in: interval) == nil)
        await #expect(viewModel.logbook(of: ["light.a"], in: interval) == nil)

        let sent = Set(stub.connection.sentCommands)
        #expect(sent.isSuperset(of: [
            "recorder/statistics_during_period",
            "energy/info",
            "recorder/get_statistics_metadata",
            "history/history_during_period",
            "logbook/get_events",
        ]))
    }

    @Test func whatThePagesAskAndChangeGoesToTheServer() async throws {
        let stub = NativeHomeStubServer.install()
        let viewModel = await stub.loadedViewModel()

        if case .success = await viewModel.browseMedia(player: .thisDevice, item: nil) {
            Issue.record("A refused browse succeeded")
        }
        if case .success = await viewModel.resolveMedia(contentId: "media-source://a") {
            Issue.record("A refused resolve succeeded")
        }
        if case .success = await viewModel.config(.areas) {} else {
            Issue.record("The areas were not read")
        }
        if case .success = await viewModel.system(.coreConfiguration) {} else {
            Issue.record("The configuration was not read")
        }
        _ = viewModel.events(ofType: "state_changed")

        #expect(stub.connection.sentCommands.contains("media_source/browse_media"))
        #expect(stub.connection.sentCommands.contains("media_source/resolve_media"))
    }

    @Test func aPictureOfTheMediaBrowserIsLookedUpForABackground() async throws {
        let home = NativeHomeStubServer.homeReply()
        let stub = NativeHomeStubServer.install { request in
            request.type.command == "media_source/resolve_media"
                ? HAData(value: ["url": "/media/local/wall.png?authSig=a", "mime_type": "image/png"])
                : home(request)
        }
        let viewModel = await stub.loadedViewModel()

        let address = await viewModel.context.resolveMediaAddress("media-source://media_source/local/wall.png")

        #expect(address == "/media/local/wall.png?authSig=a")
        #expect(stub.connection.sentCommands.contains("media_source/resolve_media"))
    }

    @Test func savingTheThemeReadsThePagesAgain() async throws {
        let home = NativeHomeStubServer.homeReply()
        let stub = NativeHomeStubServer.install { request in
            request.type.command == "frontend/set_user_data" ? HAData(value: [String: Any]()) : home(request)
        }
        let viewModel = await stub.loadedViewModel()
        let reads = stub.sent("get_panels").count

        _ = await viewModel.profile(.userData(.core))
        #expect(stub.sent("get_panels").count == reads)

        let saved = await viewModel.profile(.saveUserData(.theme, ["theme": "default"]))
        if case .failure = saved {
            Issue.record("The theme was not saved")
        }
        #expect(stub.sent("get_panels").count == reads + 1)
    }

    @Test func changingTheUsersNameReadsThemAgain() async throws {
        let home = NativeHomeStubServer.homeReply()
        let stub = NativeHomeStubServer.install { request in
            request.type.command == "person/update_own_profile" ? HAData(value: [String: Any]()) : home(request)
        }
        let viewModel = await stub.loadedViewModel()
        let reads = stub.sent("get_panels").count

        let saved = await viewModel.profile(.updateOwnProfile(name: "Alex", picture: .unchanged))
        if case .failure = saved {
            Issue.record("The name was not saved")
        }
        #expect(stub.sent("get_panels").count == reads + 1)
        let sent = try #require(stub.sent("person/update_own_profile").first)
        #expect(sent.data["name"] as? String == "Alex")
        #expect(sent.data["picture"] == nil)
    }

    @Test func theHostHandsOutWhatThePagesAreDrawnWith() async throws {
        let stub = NativeHomeStubServer.install()
        let viewModel = await stub.loadedViewModel()

        viewModel.isShowingMapOverview = true
        #expect(viewModel.router.isShowingMapOverview)
        #expect(viewModel.isShowingMapOverview)

        #expect(viewModel.surroundings().viewModel === viewModel)
        _ = viewModel.presentations(transitionNamespace: Namespace().wrappedValue)
        var picked: String?
        let picker = viewModel.viewPicker(
            title: "Rooms",
            views: [DashboardViewChoice(id: "kitchen", title: "Kitchen")],
            selection: "kitchen",
            onSelect: { picked = $0 }
        )
        picker.onSelect("hall")
        #expect(picked == "hall")

        viewModel.presentUnavailable("Editing")
        #expect(viewModel.router.unsupportedAction?.message == L10n.NativeHome.Unsupported.feature("Editing"))

        var loggedOut = false
        viewModel.onLogOut = { loggedOut = true }
        viewModel.logOut()
        #expect(loggedOut)
        // It only opens the app's settings.
        #expect(!viewModel.isLogOutDestructive)

        let absolute = await viewModel.serverURL("https://cdn.example/a.png")
        #expect(absolute?.absoluteString == "https://cdn.example/a.png")
        let relative = await viewModel.serverURL("/local/a.png")
        #expect(relative?.absoluteString == "http://homeassistant.invalid:8123/local/a.png")
        #expect(DashboardPanelStrings.app.profileSessionsConfirmDisableExpirationText("iPhone").contains("iPhone"))
    }

    /// Polls `condition` while the main actor runs what the subscriptions queued.
    private func waitUntil(_ condition: () -> Bool) async -> Bool {
        for _ in 0 ..< 1500 where !condition() {
            try? await Task.sleep(for: .milliseconds(20))
        }
        return condition()
    }
}
