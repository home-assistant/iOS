import Combine
import Foundation
import HAKit
import HAKit_Mocks
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import Testing

@MainActor
@Suite(.sharedState)
struct NativeTabBarViewModelTests {
    private func panel(_ path: String, component: String = "lovelace", title: String) -> HAPanel {
        HAPanel(
            icon: nil,
            title: title,
            path: path,
            component: component,
            showInSidebar: true,
            defaultVisible: nil,
            rawTitle: title
        )
    }

    private var panels: [HAPanel] {
        [
            panel("home", component: "home", title: "Overview"),
            panel("alpha", title: "Alpha"),
            panel("energy", component: "energy", title: "Energy"),
            panel("map", component: "map", title: "Map"),
            panel("config", component: "config", title: "Settings"),
            panel("profile", component: "profile", title: "Profile"),
        ]
    }

    private struct Fixture {
        let sut: NativeTabBarViewModel
        let overlayState: WebFrontendOverlayState
        let tabBarState: NativeTabBarState
        let snapshotStore: MacSidebarSnapshotStore
        let extrasStore: NativeTabBarExtrasStore
    }

    private let search = NativeTabBarItem.searchID
    private let assist = NativeTabBarItem.assistID

    private func makeFixture(
        _ name: String,
        panelOrder: [String]? = nil,
        hiddenPanels: [String]? = nil,
        isAdmin: Bool = true,
        isNativeHome: Bool = false,
        server: Server = ServerFixture.standard,
        additionalServers: [Server] = []
    ) -> Fixture {
        let suiteName = "NativeTabBarViewModelTests.\(name)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defaults.removePersistentDomain(forName: suiteName)

        let snapshotStore = MacSidebarSnapshotStore(userDefaults: defaults)
        snapshotStore.store(
            MacSidebarSnapshot(
                panels: panels,
                panelOrder: panelOrder,
                hiddenPanels: hiddenPanels,
                isAdmin: isAdmin,
                userName: "Bruno"
            ),
            for: server.identifier.rawValue
        )
        let overlayState = WebFrontendOverlayState()
        let tabBarState = NativeTabBarState()
        let extrasStore = NativeTabBarExtrasStore(userDefaults: defaults)
        let sut = NativeTabBarViewModel(
            sidebar: MacSidebarViewModel(server: server, overlayState: overlayState, snapshotStore: snapshotStore),
            overlayState: overlayState,
            tabBarState: tabBarState,
            nativeHomeState: NativeHomeState(isEnabled: isNativeHome),
            extrasStore: extrasStore,
            servers: { [server] + additionalServers }
        )
        return Fixture(
            sut: sut,
            overlayState: overlayState,
            tabBarState: tabBarState,
            snapshotStore: snapshotStore,
            extrasStore: extrasStore
        )
    }

    private func item(_ id: String, in sut: NativeTabBarViewModel) throws -> NativeTabBarItem {
        try #require((sut.tabItems + sut.moreItems + sut.hiddenItems).first { $0.id == id })
    }

    @Test("Without a choice the first sidebar pages fill the bar and the rest go to More")
    func defaultTabs() {
        let fixture = makeFixture("defaults")
        let sut = fixture.sut

        #expect(sut.tabItems.map(\.id) == ["home", "alpha", "energy", search])
        #expect(sut.regularTabItems.map(\.id) == ["home", "alpha", "energy"])
        #expect(sut.searchRoleItem?.kind == .search)
        // The bar has the search tab, so a page over it does not offer the search again.
        #expect(sut.hasSearchTab)
        #expect(sut.moreItems.map(\.id) == ["map", assist])
        #expect(sut.fixedItems.map(\.id) == ["config", "notifications", "profile"])
        #expect(sut.selection == .panel(id: "home"))
        #expect(sut.showsFrontend)
    }

    @Test("A page of the More list opens in a window of its own, where the device has several windows")
    func openInNewWindow() throws {
        let sut = makeFixture("newWindow").sut
        var opened: [NewWindowPage] = []
        sut.onOpenNewWindow = { opened.append($0) }
        let map = try item("map", in: sut)
        let assist = try item(assist, in: sut)

        sut.supportsMultipleWindows = { false }
        #expect(!sut.canOpenInNewWindow(map))
        sut.supportsMultipleWindows = { true }
        #expect(sut.canOpenInNewWindow(map))
        #expect(!sut.canOpenInNewWindow(assist))

        sut.openInNewWindow(assist)
        #expect(opened.isEmpty)
        sut.openInNewWindow(map)
        #expect(opened == [NewWindowPage(serverId: ServerFixture.standard.identifier.rawValue, path: "/map")])
        // This window stays where it was.
        #expect(sut.selection == .panel(id: "home"))
    }

    @Test("The sidebar order decides which pages are tabs")
    func sidebarOrderDecidesTabs() {
        let sut = makeFixture("order", panelOrder: ["map", "energy", "home", "alpha"]).sut

        #expect(sut.tabItems.map(\.id) == ["map", "energy", "home", search])
        #expect(sut.moreItems.map(\.id) == ["alpha", assist])
        #expect(sut.selection == .panel(id: "map"))
    }

    @Test("Reordering moves entries in and out of the bar; a dashboard in the fourth slot makes four plain tabs")
    func reorder() async throws {
        let fixture = makeFixture("reorder")
        let sut = fixture.sut

        sut.moveItems(fromOffsets: IndexSet(integer: 4), toOffset: 0)
        await Task.yield()
        #expect(sut.tabItems.map(\.id) == ["map", "home", "alpha", "energy"])
        #expect(sut.searchRoleItem == nil)
        // The search went to More: a page over the bar offers it in its own bar.
        #expect(!sut.hasSearchTab)
        #expect(sut.regularTabItems.count == 4)
        #expect(sut.moreItems.map(\.id) == [search, assist])
        #expect(fixture.snapshotStore.snapshot(for: ServerFixture.standard.identifier.rawValue)?.panelOrder == [
            "map",
            "home",
            "alpha",
            "energy",
        ])
        let extras = fixture.extrasStore.extras(for: ServerFixture.standard.identifier.rawValue)
        #expect(extras.searchPosition == 4)
        #expect(extras.assistPosition == 5)
    }

    @Test("Assist in the fourth slot takes the search role and Search moves on to More")
    func assistTakesTheSearchRole() throws {
        let fixture = makeFixture("assistRole")
        let sut = fixture.sut

        sut.moveItems(fromOffsets: IndexSet(integer: 5), toOffset: 3)
        #expect(sut.tabItems.map(\.id) == ["home", "alpha", "energy", assist])
        #expect(sut.searchRoleItem?.kind == .assist)
        #expect(!sut.hasSearchTab)
        #expect(sut.regularTabItems.map(\.id) == ["home", "alpha", "energy"])
        #expect(sut.moreItems.map(\.id) == [search, "map"])
        let persisted = NativeTabBarExtrasStore(
            userDefaults: UserDefaults(suiteName: "NativeTabBarViewModelTests.assistRole")!
        )
        #expect(persisted.extras(for: ServerFixture.standard.identifier.rawValue).assistPosition == 3)
        #expect(persisted.extras(for: ServerFixture.standard.identifier.rawValue).searchPosition == 4)
    }

    @Test("Search in an earlier slot is a plain tab and the fourth dashboard fills the bar")
    func searchAsPlainTab() {
        let sut = makeFixture("searchPlain").sut

        sut.moveItems(fromOffsets: IndexSet(integer: 3), toOffset: 0)
        #expect(sut.tabItems.map(\.id) == [search, "home", "alpha", "energy"])
        #expect(sut.searchRoleItem == nil)
        #expect(sut.regularTabItems.map(\.id) == [search, "home", "alpha", "energy"])
    }

    @Test("Hidden Search and Assist wait in the hidden list and come back at the end")
    func hideAndShowExtras() throws {
        let sut = makeFixture("hideExtras").sut

        try sut.hide(item(search, in: sut))
        #expect(sut.tabItems.map(\.id) == ["home", "alpha", "energy", "map"])
        #expect(sut.moreItems.map(\.id) == [assist])
        #expect(sut.hiddenItems.map(\.id) == [search])

        try sut.show(item(search, in: sut))
        #expect(sut.moreItems.map(\.id) == [assist, search])
        #expect(sut.hiddenItems.isEmpty)

        try sut.show(item(search, in: sut))
        #expect(sut.moreItems.map(\.id) == [assist, search])
    }

    @Test("Assist as a tab runs the action and hands the selection back; from More it leaves the selection alone")
    func assistActions() async throws {
        let sut = makeFixture("assistActions").sut
        var sourceFrames: [CGRect?] = []
        sut.onAssist = { sourceFrames.append($0) }
        sut.locateTabButton = { title, trailing in
            title == L10n.TabBar.Item.assist && trailing ? CGRect(x: 1, y: 2, width: 3, height: 4) : nil
        }

        sut.didSelect(.more)
        try sut.open(item(assist, in: sut), sourceFrame: CGRect(x: 5, y: 6, width: 7, height: 8))
        #expect(sourceFrames == [CGRect(x: 5, y: 6, width: 7, height: 8)])
        #expect(sut.selection == .more)
        #expect(!sut.moreShowsFrontend)

        sut.moveItems(fromOffsets: IndexSet(integer: 5), toOffset: 3)
        sut.didSelect(.assist)
        #expect(sourceFrames.count == 2)
        #expect(sourceFrames.last == CGRect(x: 1, y: 2, width: 3, height: 4))

        sut.usesVerticalBar = true
        sut.didSelect(.assist)
        #expect(sourceFrames.count == 3)
        #expect(sourceFrames[2] == nil)
        sut.usesVerticalBar = false
        #expect(sut.selection == .assist)
        #expect(!sut.showsFrontend)

        try await Task.sleep(for: .milliseconds(50))
        #expect(sut.selection == .more)
        #expect(!sut.moreShowsFrontend)
    }

    @Test("The extras store keeps positions per server and drops unreadable data")
    func extrasStore() {
        let suiteName = "NativeTabBarViewModelTests.extrasStore"
        let defaults = UserDefaults(suiteName: suiteName)!
        defaults.removePersistentDomain(forName: suiteName)
        defaults.set(Data("not json".utf8), forKey: NativeTabBarExtrasStore.storageKey)

        let store = NativeTabBarExtrasStore(userDefaults: defaults)
        #expect(store.extras(for: "server") == .standard)
        #expect(defaults.data(forKey: NativeTabBarExtrasStore.storageKey) == nil)

        let extras = NativeTabBarExtras(searchPosition: nil, assistPosition: 1)
        store.setExtras(extras, for: "server")
        store.setExtras(extras, for: "server")
        #expect(NativeTabBarExtrasStore(userDefaults: defaults).extras(for: "server") == extras)
        #expect(NativeTabBarExtrasStore(userDefaults: defaults).extras(for: "other") == .standard)
    }

    @Test("Moving the selected tab out of the bar keeps its page on screen from More")
    func reorderingSelectedTabOut() async throws {
        let sut = makeFixture("reorderSelected").sut

        sut.didSelect(.panel(id: "alpha"))
        sut.moveItems(fromOffsets: IndexSet(integer: 1), toOffset: 6)
        await Task.yield()

        #expect(sut.tabItems.map(\.id) == ["home", "energy", search, "map"])
        #expect(sut.searchRoleItem == nil)
        #expect(sut.moreItems.map(\.id) == [assist, "alpha"])
        #expect(sut.selection == .more)
        #expect(sut.moreShowsFrontend)
    }

    @Test("Pages hidden in the sidebar preferences stay out of the bar and More but are listed as hidden")
    func hiddenPagesStayOut() {
        let sut = makeFixture("hidden", hiddenPanels: ["alpha"]).sut

        #expect(sut.tabItems.map(\.id) == ["home", "energy", "map", search])
        #expect(sut.moreItems.map(\.id) == [assist])
        #expect(sut.hiddenItems.map(\.id) == ["alpha"])
    }

    @Test("Everything but the default dashboard and the header rows can be hidden")
    func canHide() throws {
        let sut = makeFixture("canHide").sut
        let settings = try #require(sut.settingsItem)
        let home = try item("home", in: sut)
        let map = try item("map", in: sut)
        let searchItem = try item(search, in: sut)
        let assistItem = try item(assist, in: sut)

        #expect(!sut.canHide(home))
        #expect(sut.canHide(map))
        #expect(sut.canHide(searchItem))
        #expect(sut.canHide(assistItem))
        #expect(!sut.canHide(NativeTabBarItem(kind: .panel(settings))))
    }

    @Test("A default page that changes without moving a tab is drawn")
    func defaultPageChangeIsDrawn() async throws {
        let previousCachedApis = Current.cachedApis
        defer { Current.cachedApis = previousCachedApis }
        // Only a server with an address is asked for its default page.
        let sut = makeFixture(
            "defaultPageChange",
            panelOrder: ["home", "alpha", "energy", "map"],
            server: .fake()
        ).sut
        let sidebar = sut.sidebar
        let api = HomeAssistantAPI(server: sidebar.server)
        let connection = HAMockConnection()
        api.connection = connection
        Current.setCachedApi(api, for: sidebar.server.identifier)
        sidebar.start()
        defer {
            sidebar.stop()
            connection.pendingRequests.removeAll()
            connection.pendingSubscriptions.removeAll()
        }
        let tabs = sut.tabItems.map(\.id)
        let alpha = try item("alpha", in: sut)
        try #require(sut.canHide(alpha))
        var wasToldWhileDefault = false
        let changes = sut.objectWillChange.sink { [weak sut] in
            wasToldWhileDefault = wasToldWhileDefault || sut?.canHide(alpha) == false
        }
        defer { changes.cancel() }

        let subscription = try #require(connection.pendingSubscriptions.first {
            $0.request.type.command == "frontend/subscribe_system_data"
        })
        subscription.handler(subscription.cancellable, .dictionary([
            "value": [FrontendDefaultPanelData.defaultPanelKey: "alpha"],
        ]))

        let deadline = Date().addingTimeInterval(10)
        while !wasToldWhileDefault, Date() < deadline {
            try await Task.sleep(for: .milliseconds(10))
        }
        #expect(wasToldWhileDefault)
        #expect(sut.tabItems.map(\.id) == tabs)
    }

    @Test("Hiding a page removes it from More; showing it again appends it to More")
    func hideAndShowFromMore() async throws {
        let sut = makeFixture("hideShow").sut

        try sut.hide(item("map", in: sut))
        await Task.yield()
        #expect(sut.moreItems.map(\.id) == [assist])
        #expect(sut.hiddenItems.map(\.id) == ["map"])
        #expect(sut.tabItems.map(\.id) == ["home", "alpha", "energy", search])

        try sut.show(item("map", in: sut))
        await Task.yield()
        #expect(sut.moreItems.map(\.id) == ["map", assist])
        #expect(sut.hiddenItems.isEmpty)
    }

    @Test("Hiding the selected tab promotes the next page and keeps the hidden page on screen from More")
    func hideTab() async throws {
        let sut = makeFixture("hideTab").sut

        sut.didSelect(.panel(id: "alpha"))
        try sut.hide(item("alpha", in: sut))
        await Task.yield()
        #expect(sut.tabItems.map(\.id) == ["home", "energy", "map", search])
        #expect(sut.hiddenItems.map(\.id) == ["alpha"])
        #expect(sut.selection == .more)
        #expect(sut.moreShowsFrontend)

        try sut.show(item("alpha", in: sut))
        await Task.yield()
        #expect(sut.tabItems.map(\.id) == ["home", "energy", "map", search])
        #expect(sut.moreItems.map(\.id) == ["alpha", assist])
    }

    @Test("The default dashboard and header pages ignore hide requests")
    func hideIgnoresProtectedPages() async throws {
        let sut = makeFixture("hideProtected").sut
        let settings = try #require(sut.settingsItem)

        try sut.hide(item("home", in: sut))
        sut.hide(NativeTabBarItem(kind: .panel(settings)))
        await Task.yield()
        #expect(sut.hiddenItems.isEmpty)
        #expect(sut.tabItems.map(\.id) == ["home", "alpha", "energy", search])
    }

    @Test("The More header exposes profile, notifications and, for admins only, Settings")
    func headerItems() {
        let admin = makeFixture("headerAdmin").sut
        #expect(admin.profileItem?.kind == .profile)
        #expect(admin.notificationsItem?.kind == .notifications)
        #expect(admin.settingsItem?.id == "config")

        let user = makeFixture("headerUser", isAdmin: false).sut
        #expect(user.settingsItem == nil)
        #expect(user.profileItem != nil)
    }

    @Test("Navigating the visible frontend to a pinned page selects its tab; hidden, it is left alone")
    func selectionFollowsPath() async throws {
        let fixture = makeFixture("path")
        let sut = fixture.sut

        fixture.overlayState.currentPath = "/energy/overview"
        await Task.yield()
        #expect(sut.selection == .panel(id: "energy"))

        sut.didSelect(.more)
        #expect(!sut.showsFrontend)
        fixture.overlayState.currentPath = "/alpha"
        await Task.yield()
        #expect(sut.selection == .more)
    }

    @Test("Opening a page that is not pinned shows the frontend from More; the hamburger brings the list back")
    func openFromMore() async throws {
        let fixture = makeFixture("openFromMore")
        let sut = fixture.sut
        let map = try #require(sut.moreItems.first)

        sut.didSelect(.more)
        sut.open(map)
        #expect(sut.selection == .more)
        #expect(sut.moreShowsFrontend)
        #expect(sut.showsFrontend)

        fixture.tabBarState.requestMore()
        await Task.yield()
        #expect(sut.selection == .more)
        #expect(!sut.moreShowsFrontend)

        sut.open(map)
        sut.didSelect(.more)
        #expect(!sut.moreShowsFrontend)
    }

    @Test("An entry that is already a tab opens by selecting its tab, from the More list or the sidebar")
    func openingAPinnedEntrySelectsItsTab() throws {
        let sut = makeFixture("openPinned").sut

        sut.didSelect(.more)
        try sut.open(item("alpha", in: sut))
        #expect(sut.selection == .panel(id: "alpha"))

        sut.didSelect(.more)
        let row = try #require(sut.sidebar.mainItems.first { $0.id == "energy" })
        sut.open(row)
        #expect(sut.selection == .panel(id: "energy"))
    }

    @Test("Search opened from More brings the frontend back from More and opens the quick search")
    func searchFromMoreRevealsTheFrontendFromMore() async throws {
        let fixture = makeFixture("searchFromMore")
        let sut = fixture.sut
        var quickSearchCount = 0
        sut.onQuickSearch = { quickSearchCount += 1 }
        // Assist takes the fourth slot, so Search moves on to More.
        sut.moveItems(fromOffsets: IndexSet(integer: 5), toOffset: 3)
        let map = try item("map", in: sut)
        sut.didSelect(.more)
        sut.open(map)
        fixture.tabBarState.requestMore()
        await Task.yield()
        #expect(!sut.showsFrontend)

        try sut.open(item(search, in: sut))

        #expect(quickSearchCount == 1)
        #expect(sut.selection == .more)
        #expect(sut.moreShowsFrontend)
    }

    @Test("Navigation from outside the bar brings the frontend back where it last was")
    func externalNavigationRevealsFrontend() async throws {
        let fixture = makeFixture("external")
        let sut = fixture.sut

        sut.didSelect(.panel(id: "alpha"))
        sut.didSelect(.more)
        #expect(!sut.showsFrontend)

        fixture.overlayState.externalNavigationRequests.send()
        await Task.yield()
        #expect(sut.selection == .panel(id: "alpha"))
    }

    @Test("The bar hides while the frontend's more-info dialog is up and comes back when it closes")
    func moreInfoDialogHidesTheBar() async throws {
        let fixture = makeFixture("moreInfo")
        let sut = fixture.sut
        #expect(!sut.isTabBarHidden)

        fixture.overlayState.isMoreInfoDialogOpen = true
        await Task.yield()
        #expect(sut.isTabBarHidden)

        fixture.overlayState.isMoreInfoDialogOpen = false
        await Task.yield()
        #expect(!sut.isTabBarHidden)
    }

    @Test("The Search tab opens the frontend's quick search and hands the selection back to the frontend")
    func searchTabOpensQuickSearch() async throws {
        let sut = makeFixture("search").sut
        var quickSearchCount = 0
        sut.onQuickSearch = { quickSearchCount += 1 }

        sut.didSelect(.more)
        sut.didSelect(.search)
        #expect(quickSearchCount == 1)
        #expect(sut.selection == .search)

        try await Task.sleep(for: .milliseconds(50))
        #expect(sut.selection == .panel(id: "home"))
        #expect(sut.showsFrontend)
    }

    @Test("With the native home on, the Search tab is a tab of its own, left for the tab it came from")
    func nativeHomeSearchIsATab() async throws {
        let sut = makeFixture("nativeSearch", isNativeHome: true).sut
        var quickSearchCount = 0
        sut.onQuickSearch = { quickSearchCount += 1 }
        // Where the app starts is said once it has started.
        try await Task.sleep(for: .milliseconds(50))

        sut.didSelect(.panel(id: "alpha"))
        sut.didSelect(.search)
        try await Task.sleep(for: .milliseconds(50))
        #expect(quickSearchCount == 0)
        #expect(sut.selection == .search)

        sut.leaveSearch()
        #expect(sut.selection == .panel(id: "alpha"))
        // Anywhere but on the search, leaving it does nothing.
        sut.leaveSearch()
        #expect(sut.selection == .panel(id: "alpha"))
    }

    @Test("With the native home on, Search moved among the first tabs opens the search instead of a blank tab")
    func nativeHomeSearchAsAPlainTabOpensTheSearch() async throws {
        let sut = makeFixture("nativeSearchPlain", isNativeHome: true).sut
        var quickSearchCount = 0
        sut.onQuickSearch = { quickSearchCount += 1 }
        try await Task.sleep(for: .milliseconds(50))
        sut.moveItems(fromOffsets: IndexSet(integer: 3), toOffset: 0)
        #expect(sut.searchRoleItem == nil)
        sut.didSelect(.panel(id: "alpha"))

        sut.didSelect(.search)
        try await Task.sleep(for: .milliseconds(50))

        #expect(quickSearchCount == 1)
        #expect(sut.selection == .panel(id: "alpha"))
    }

    @Test("Notifications open in the app's own screen over the tab that is on; header pages open from More")
    func headerItemsOpen() throws {
        let sut = makeFixture("headerOpen").sut
        var navigated: [String] = []
        var drawersShown = 0
        sut.sidebar.onNavigate = { navigated.append($0) }
        sut.sidebar.onShowNotifications = { drawersShown += 1 }
        let notifications = try #require(sut.notificationsItem)
        let profile = try #require(sut.profileItem)

        sut.didSelect(.more)
        #expect(!sut.showsNotifications)
        sut.open(notifications)
        // The frontend's drawer is not asked for, and the More tab stays on its list.
        #expect(sut.showsNotifications)
        #expect(drawersShown == 0)
        #expect(sut.selection == .more)
        #expect(!sut.moreShowsFrontend)
        #expect(sut.notifications.notifications.isEmpty)

        sut.open(profile)
        #expect(navigated == ["/profile"])
        #expect(sut.selection == .more)
        #expect(sut.moreShowsFrontend)

        sut.didSelect(.panel(id: "alpha"))
        #expect(navigated == ["/profile", "/alpha"])
        sut.didSelect(.panel(id: "alpha"))
        #expect(navigated == ["/profile", "/alpha", "/alpha"])
    }

    @Test("With the native home on, the bell asks its pages for the notifications, which present them")
    func nativeHomeNotificationsAreItsPagesToPresent() throws {
        let sut = makeFixture("nativeNotifications", isNativeHome: true).sut
        var asked = 0
        sut.sidebar.onShowNotifications = { asked += 1 }
        let notifications = try #require(sut.notificationsItem)

        sut.open(notifications)

        #expect(asked == 1)
        #expect(!sut.showsNotifications)
    }

    @Test("App Settings opens the settings sheet zooming out of the More tab's gear")
    func showAppSettings() {
        let sut = makeFixture("appSettings").sut
        let presenter = AppSettingsPresenter()

        sut.showAppSettings(using: presenter)
        #expect(presenter.isSheetPresented)
        #expect(presenter.mode == .full)
        #expect(presenter.zoomSourceID == NativeTabBarViewModel.appSettingsTransitionID)
    }

    @Test("The gear opens Home Assistant Settings when there is one, otherwise the app's settings")
    func openSettings() {
        let admin = makeFixture("gearAdmin").sut
        var navigated: [String] = []
        admin.sidebar.onNavigate = { navigated.append($0) }
        let presenter = AppSettingsPresenter()

        admin.openSettings(using: presenter)
        #expect(navigated == ["/config"])
        #expect(!presenter.isSheetPresented)

        let user = makeFixture("gearUser", isAdmin: false).sut
        user.sidebar.onNavigate = { navigated.append($0) }
        user.openSettings(using: nil)
        #expect(navigated == ["/config"])

        user.openSettings(using: presenter, zoomingFrom: "gear")
        #expect(navigated == ["/config"])
        #expect(presenter.isSheetPresented)
        #expect(presenter.zoomSourceID == "gear")
    }

    @Test("Switching to another server goes through the app coordinator; the current one is left alone")
    func openServer() async {
        let other = ServerFixture.withRemoteConnection
        let single = makeFixture("singleServer").sut
        #expect(!single.hasMultipleServers)
        #expect(single.otherServers.isEmpty)

        let sut = makeFixture("openServer", additionalServers: [other]).sut
        #expect(sut.hasMultipleServers)
        #expect(sut.otherServers.map(\.identifier) == [other.identifier])
        #expect(sut.servers.map(\.identifier) == [ServerFixture.standard.identifier, other.identifier])

        // Handed to the view model rather than registered with the scene manager: the app-wide
        // coordinator is whatever registered last, so other tests' work reaches it, and a callback this
        // test leaves on it would resume a continuation the test has already finished with.
        let coordinator = MockAppCoordinator()
        sut.appCoordinator = { .value(coordinator) }
        sut.open(server: ServerFixture.standard)
        await withCheckedContinuation { continuation in
            coordinator.onOpenServer = { continuation.resume() }
            sut.open(server: other)
        }
        #expect(coordinator.openedServers.map(\.identifier) == [other.identifier])

        sut.open(serverIdentifier: "unknown")
        await withCheckedContinuation { continuation in
            coordinator.onOpenServer = { continuation.resume() }
            sut.open(serverIdentifier: other.identifier)
        }
        #expect(coordinator.openedServers.map(\.identifier) == [other.identifier, other.identifier])
    }

    @Test("Customize opens from the More button with a zoom and from a long press without one")
    func showCustomize() {
        let sut = makeFixture("customize").sut
        #expect(!sut.showsCustomize)

        sut.showCustomize(zoomingFromButton: false)
        #expect(sut.showsCustomize)
        #expect(!sut.customizeZoomsFromButton)

        sut.showsCustomize = false
        sut.showCustomize(zoomingFromButton: true)
        #expect(sut.showsCustomize)
        #expect(sut.customizeZoomsFromButton)
    }

    // MARK: - The App Labs native home: the tabs are the app's own pages

    @Test("With the native home on, the app starts on the selected tab's page")
    func nativeHomeStartsOnTheSelectedTab() {
        let fixture = makeFixture("nativeStart", isNativeHome: true)

        #expect(fixture.sut.isNativeHome)
        #expect(fixture.sut.selection == .panel(id: "home"))
        #expect(fixture.overlayState.currentPath == "/home")
        #expect(fixture.sut.nativeHome.router.address == "/home")
    }

    @Test("Without it, where the app is stays the frontend's to say")
    func webFrontendSaysWhereItIs() {
        let fixture = makeFixture("webStart")

        #expect(!fixture.sut.isNativeHome)
        #expect(fixture.overlayState.currentPath == nil)
    }

    @Test("A tab shows where the app is when that is inside it, and its own page otherwise")
    func nativeHomeTabAddresses() throws {
        let fixture = makeFixture("nativeAddresses", isNativeHome: true)
        let sut = fixture.sut
        let home = try item("home", in: sut)
        let alpha = try item("alpha", in: sut)

        #expect(sut.address(for: home) == "/home")
        #expect(sut.address(for: alpha) == "/alpha")

        fixture.overlayState.currentPath = "/alpha/garden"
        #expect(sut.address(for: alpha) == "/alpha/garden")
        #expect(sut.address(for: home) == "/home")
    }

    @Test("A page the native home moves to follows into its tab, or into More when it has none")
    func nativeHomeMovesBetweenTabs() async throws {
        let fixture = makeFixture("nativeMoves", isNativeHome: true)
        let sut = fixture.sut

        sut.nativeHome.router.move(to: "/alpha/garden")
        try await Task.sleep(for: .milliseconds(50))
        #expect(sut.selection == .panel(id: "alpha"))
        #expect(sut.nativeHome.router.address == "/alpha/garden")

        // The map has no tab: it is in More.
        sut.nativeHome.router.move(to: "/map")
        try await Task.sleep(for: .milliseconds(50))
        #expect(sut.selection == .more)
        #expect(sut.moreShowsFrontend)
        #expect(sut.morePage.address == "/map")
        #expect(sut.morePage.title == "Map")
        // It is shown over the whole screen, out of its row of the list.
        #expect(sut.isShowingMorePage)
        #expect(NativeTabBarViewModel.morePageTransitionID(itemId: "map") == "nativeTabBarMorePage.map")

        // Closed, the list is back, and the page can be opened again.
        sut.closeMorePage()
        #expect(sut.selection == .more)
        #expect(!sut.isShowingMorePage)
        try sut.open(item("map", in: sut))
        #expect(sut.isShowingMorePage)
        // In a tab, nothing is shown over the screen.
        sut.didSelect(.panel(id: "alpha"))
        #expect(!sut.isShowingMorePage)
        sut.nativeHome.router.move(to: "/map")
        try await Task.sleep(for: .milliseconds(50))
        #expect(sut.isShowingMorePage)

        // Back on the list, the tabs changing does not bring the page back: hiding Assist rebuilds
        // them at once with the map still in More,
        sut.didSelect(.more)
        #expect(!sut.moreShowsFrontend)
        try sut.hide(item(assist, in: sut))
        #expect(sut.selection == .more)
        #expect(!sut.moreShowsFrontend)
        #expect(sut.moreItems.map(\.id) == ["map"])
        // and hiding Energy, once the list behind the tabs follows, promotes the map into the bar
        // without opening it.
        try sut.hide(item("energy", in: sut))
        for _ in 0 ..< 50 where !sut.regularTabItems.contains(where: { $0.id == "map" }) {
            try await Task.sleep(for: .milliseconds(10))
        }
        #expect(sut.regularTabItems.map(\.id).contains("map"))
        #expect(sut.selection == .more)
        #expect(!sut.moreShowsFrontend)
        #expect(!sut.isShowingMorePage)
    }

    @Test("With the native home on, the profile opens over whatever is on screen, which stays where it is")
    func nativeHomeProfileOpensInPlace() throws {
        let sut = makeFixture("nativeProfile", isNativeHome: true).sut
        var navigated: [String] = []
        sut.sidebar.onNavigate = { navigated.append($0) }
        let profile = try #require(sut.profileItem)

        for tab in [NativeTabBarTab.panel(id: "alpha"), .more, .search] {
            sut.didSelect(tab)
            navigated = []

            sut.open(profile)

            #expect(sut.nativeHome.router.isShowingProfile)
            #expect(sut.selection == tab)
            #expect(!sut.isShowingMorePage)
            #expect(navigated.isEmpty)
            sut.nativeHome.router.isShowingProfile = false
        }
    }

    @Test("The profile's server settings open over everything, the More page's cover included")
    func serverSettingsOpenOverEverything() async throws {
        let sut = makeFixture("serverSettings", isNativeHome: true).sut
        let coordinator = MockAppCoordinator()
        sut.appCoordinator = { .value(coordinator) }
        try sut.open(item("map", in: sut))
        #expect(sut.isShowingMorePage)

        sut.nativeHome.logOut()
        for _ in 0 ..< 50 where !coordinator.showSettingsCalled {
            try await Task.sleep(for: .milliseconds(10))
        }

        #expect(!sut.isShowingMorePage)
        #expect(coordinator.dismissPresentedContentCallCount == 1)
        #expect(coordinator.showSettingsCalled)
    }

    @Test("A summary the home dashboard opens belongs to the home dashboard's tab")
    func nativeHomeSummariesStayWithTheHomeDashboard() {
        let native = makeFixture("nativeSummaries", isNativeHome: true).sut
        // Lights has an address of its own and no entry in the list: it is a view of the home.
        #expect(native.itemId(forPath: "/light") == "home")
        #expect(native.itemId(forPath: "/home/areas-kitchen") == "home")
        // A page with an entry of its own, or that is no view of the home, is its own.
        #expect(native.itemId(forPath: "/alpha/garden") == "alpha")
        #expect(native.itemId(forPath: "/energy") == "energy")
        #expect(native.itemId(forPath: nil) == nil)

        // With the frontend on screen, an address is the frontend's to place.
        let web = makeFixture("webSummaries", isNativeHome: false).sut
        #expect(web.itemId(forPath: "/light") == "light")
    }

    @Test("With the native home on, the gear opens the app's settings even for an administrator")
    func nativeHomeSettingsAreTheApps() {
        let fixture = makeFixture("nativeSettings", isNativeHome: true)
        let presenter = AppSettingsPresenter()
        #expect(fixture.sut.settingsItem != nil)

        fixture.sut.openSettings(using: presenter)

        #expect(presenter.isSheetPresented)
        #expect(fixture.sut.selection == .panel(id: "home"))
        #expect(!fixture.sut.moreShowsFrontend)
    }

    @Test("Going back to the root selects the first tab with nothing pushed over it")
    func nativeHomeShowRoot() {
        let fixture = makeFixture("nativeRoot", isNativeHome: true)
        let sut = fixture.sut
        sut.didSelect(.panel(id: "alpha"))
        sut.nativeHome.router.path = ["lights"]

        sut.showRoot()

        #expect(sut.selection == .panel(id: "home"))
        #expect(sut.nativeHome.router.path.isEmpty)
    }

    @Test("Without an injected list the servers are the app's registered servers")
    func defaultServers() {
        let overlayState = WebFrontendOverlayState()
        let sut = NativeTabBarViewModel(
            sidebar: MacSidebarViewModel(server: ServerFixture.standard, overlayState: overlayState),
            overlayState: overlayState,
            tabBarState: NativeTabBarState()
        )
        #expect(sut.servers.map(\.identifier) == Current.servers.all.map(\.identifier))
    }

    @Test("Starting and stopping forwards to the sidebar without a connection")
    func startStop() {
        let sut = makeFixture("startStop").sut
        sut.start()
        sut.stop()
        #expect(sut.tabItems.count == 4)
    }
}
