import Combine
import Foundation
import PromiseKit
import Shared
import SwiftUI

/// Lays the list's first entries out as tabs, then More, and tracks in which tab the single web frontend shows.
///
/// With the App Labs native home on there is no web frontend: the tabs show the app's own pages, and
/// "where the frontend is" is the page the app is on, which this model keeps in `overlayState`.
@MainActor
final class NativeTabBarViewModel: ObservableObject {
    static let maximumTabs = 4
    static let appSettingsTransitionID = "nativeTabBarAppSettings"
    static let customizeTransitionID = "nativeTabBarCustomize"

    /// What a row of the More tab's list is called as a transition source, for the page that
    /// grows out of it.
    static func morePageTransitionID(itemId: String) -> String {
        "nativeTabBarMorePage.\(itemId)"
    }

    @Published private(set) var tabItems: [NativeTabBarItem] = []
    /// Entries that did not make it into the bar, in list order.
    @Published private(set) var moreItems: [NativeTabBarItem] = []
    @Published private(set) var fixedItems: [MacSidebarItem] = []
    @Published private(set) var hiddenItems: [NativeTabBarItem] = []
    @Published private(set) var selection: NativeTabBarTab
    /// The More tab shows its list until the user opens a page from it, then the frontend takes over.
    @Published private(set) var moreShowsFrontend = false
    /// The bar steps aside while the frontend's more-info dialog is up, until it closes or the frontend navigates.
    @Published private(set) var isTabBarHidden = false
    @Published var showsCustomize = false
    /// Whether the server's notifications are up, in the app's own screen over the tabs. The native
    /// home presents them itself.
    @Published var showsNotifications = false
    /// The notifications that screen lists: the ones the bell counts.
    private(set) lazy var notifications = NativeTabBarNotificationsModel(sidebar: sidebar)
    private(set) var customizeZoomsFromButton = true
    @Published private(set) var accentColor: Color = .haPrimary
    /// What the bar and the pages' own controls are tinted with. The native home's follow the theme
    /// it draws in, not the one the web frontend last reported.
    var pageTint: Color {
        isNativeHome ? .haPrimary : accentColor
    }

    @Published private(set) var badgeColor: Color = .haPrimary
    @Published private(set) var badgeTextColor: Color = .white
    /// What the bell's count is drawn in: with the native home on, the theme that draws in.
    var pageBadgeColor: Color {
        isNativeHome ? NativeHomeBadgeColors.background : badgeColor
    }

    var pageBadgeTextColor: Color {
        isNativeHome ? NativeHomeBadgeColors.text : badgeTextColor
    }

    let sidebar: MacSidebarViewModel
    /// What the frontend reports about itself, for what is layered over it inside a tab.
    let overlayState: WebFrontendOverlayState
    /// The App Labs native home, which draws the tabs' pages in place of the frontend. One for the
    /// whole bar, so moving between tabs does not load it again.
    private(set) lazy var nativeHome: NativeHomeViewModel = {
        let nativeHome = NativeHomeViewModel(server: sidebar.server)
        nativeHome.usesVerticalBar = usesVerticalBar
        // Its search finds the pages of the sidebar, hidden ones too.
        nativeHome.sidebarSearchItems = { [weak self] in
            guard let self else {
                return []
            }
            return (mainItems + hiddenSidebarItems).compactMap(\.searchItem)
        }
        // The page the app is on is this model's to keep, since the tabs follow it.
        nativeHome.router.onMove = { [weak self] address in
            self?.overlayState.currentPath = address
        }
        nativeHome.router.didMove(to: overlayState.currentPath)
        // On the More tab's list, or the search, no page is on screen to show what is pushed over it.
        nativeHome.router.isPageOnScreen = { [weak self] in
            self?.showsFrontend ?? true
        }
        nativeHome.onLogOut = { [weak self] in
            self?.showServerSettings()
        }
        // A change to the sidebar made from the app's own pages is read back into the bar.
        nativeHome.onSidebarChanged = { [weak self] in
            self?.sidebar.refresh()
        }
        // Home Assistant's settings are listed in the app's own.
        nativeHome.router.onOpenSettings = { [weak self] in
            self?.appCoordinator().done { $0.showSettings() }
        }
        return nativeHome
    }()

    /// Whether the App Labs native home is on, and with it no web frontend anywhere.
    @Published private(set) var isNativeHome: Bool
    /// Opens the frontend's own quick search; the Search tab is an action, never a selected tab.
    var onQuickSearch: (() -> Void)?
    /// Opens Assist, zooming out of the given window frame when the tap has one.
    var onAssist: ((CGRect?) -> Void)?
    var locateTabButton: (_ title: String, _ trailing: Bool) -> CGRect? = {
        NativeTabBarButtonLocator.frame(ofButtonTitled: $0, trailing: $1)
    }

    /// The vertical bar draws its tabs out of process, so there is no spot on screen to zoom out of.
    var usesVerticalBar = false {
        didSet {
            // The app's own pages draw their bar's items for the layout too.
            if isNativeHome, nativeHome.usesVerticalBar != usesVerticalBar {
                nativeHome.usesVerticalBar = usesVerticalBar
            }
        }
    }

    /// The coordinator of the window this tab bar lives in, so switching servers from it stays in that window.
    var appCoordinator: () -> Guarantee<AppCoordinator> = { Current.sceneManager.appCoordinator }

    var supportsMultipleWindows: () -> Bool = { Current.sceneManager.supportsMultipleScenes }
    var onOpenNewWindow: (NewWindowPage) -> Void = { Current.sceneManager.openNewWindow(showing: $0) }

    private let allServers: () -> [Server]
    private let extrasStore: NativeTabBarExtrasStore
    private var extras: NativeTabBarExtras
    private var mainItems: [MacSidebarItem] = []
    private var hiddenSidebarItems: [MacSidebarItem] = []
    /// Published for the app's own pages, which are drawn from it; the frontend draws itself.
    @Published private var currentPath: String?
    private var lastFrontendTab: NativeTabBarTab?
    private var cancellables = Set<AnyCancellable>()

    init(
        sidebar: MacSidebarViewModel,
        overlayState: WebFrontendOverlayState,
        tabBarState: NativeTabBarState? = nil,
        nativeHomeState: NativeHomeState? = nil,
        extrasStore: NativeTabBarExtrasStore? = nil,
        servers: @escaping () -> [Server] = { Current.servers.all }
    ) {
        let tabBarState = tabBarState ?? .shared
        let nativeHomeState = nativeHomeState ?? .shared
        let extrasStore = extrasStore ?? .shared
        self.isNativeHome = nativeHomeState.isEnabled
        self.sidebar = sidebar
        self.overlayState = overlayState
        self.allServers = servers
        self.extrasStore = extrasStore
        self.extras = extrasStore.extras(for: sidebar.server.identifier.rawValue)
        self.selection = .more
        self.mainItems = sidebar.mainItems
        self.fixedItems = sidebar.fixedItems
        self.hiddenSidebarItems = sidebar.hiddenItems
        self.accentColor = sidebar.accentColor
        self.badgeColor = sidebar.badgeColor
        self.badgeTextColor = sidebar.badgeTextColor
        rebuild()
        self.selection = tabItems.first?.sidebarItem.map { .panel(id: $0.id) } ?? .more
        self.lastFrontendTab = selection

        sidebar.$mainItems
            .combineLatest(sidebar.$fixedItems, sidebar.$hiddenItems)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] mainItems, fixedItems, hiddenItems in
                self?.mainItems = mainItems
                self?.fixedItems = fixedItems
                self?.hiddenSidebarItems = hiddenItems
                self?.rebuild()
            }
            .store(in: &cancellables)

        // Which page can't be hidden is asked of the sidebar when it is drawn.
        sidebar.$defaultPanelPath
            .removeDuplicates()
            .dropFirst()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.objectWillChange.send()
            }
            .store(in: &cancellables)

        sidebar.$accentColor
            .receive(on: DispatchQueue.main)
            .sink { [weak self] accentColor in
                self?.accentColor = accentColor
            }
            .store(in: &cancellables)

        sidebar.$badgeColor
            .combineLatest(sidebar.$badgeTextColor)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] badgeColor, badgeTextColor in
                self?.badgeColor = badgeColor
                self?.badgeTextColor = badgeTextColor
            }
            .store(in: &cancellables)

        overlayState.$currentPath
            .receive(on: DispatchQueue.main)
            .sink { [weak self] path in
                guard let self else { return }
                self.currentPath = path
                syncSelectionWithCurrentPath(didMove: true)
                if isNativeHome {
                    nativeHome.router.didMove(to: path)
                }
            }
            .store(in: &cancellables)

        nativeHomeState.$isEnabled
            .removeDuplicates()
            .dropFirst()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] isEnabled in
                guard let self else { return }
                self.isNativeHome = isEnabled
                // Where the web frontend was says nothing of where the app's own pages are, and
                // the other way around: each starts from the tab that is selected.
                self.overlayState.currentPath = nil
                moveToSelectedTabIfNowhere()
            }
            .store(in: &cancellables)
        moveToSelectedTabIfNowhere()

        overlayState.externalNavigationRequests
            .receive(on: DispatchQueue.main)
            .sink { [weak self] in
                self?.revealFrontend()
            }
            .store(in: &cancellables)

        overlayState.$isMoreInfoDialogOpen
            .removeDuplicates()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] isOpen in
                self?.isTabBarHidden = isOpen
            }
            .store(in: &cancellables)

        tabBarState.moreRequests
            .receive(on: DispatchQueue.main)
            .sink { [weak self] in
                self?.showMoreList()
            }
            .store(in: &cancellables)
    }

    var showsFrontend: Bool {
        switch selection {
        case .panel: return true
        case .more: return moreShowsFrontend
        case .search, .assist: return false
        }
    }

    /// Search or Assist in the last slot of the bar, shown in the bar's search role rather than as a plain tab.
    var searchRoleItem: NativeTabBarItem? {
        guard tabItems.count == Self.maximumTabs, let last = tabItems.last, last.sidebarItem == nil else { return nil }
        return last
    }

    /// Whether the bar has the search among its tabs, in the search role or as a plain tab: a
    /// page shown over the bar does not offer the search a second time in its own bar.
    var hasSearchTab: Bool {
        tabItems.contains { $0.kind == .search }
    }

    var regularTabItems: [NativeTabBarItem] {
        tabItems.filter { $0.id != searchRoleItem?.id }
    }

    /// The More header's rows: the user's profile, the notifications drawer and, for admins, Settings.
    var profileItem: MacSidebarItem? {
        fixedItems.first { $0.kind == .profile }
    }

    var notificationsItem: MacSidebarItem? {
        fixedItems.first { $0.kind == .notifications }
    }

    var settingsItem: MacSidebarItem? {
        fixedItems.first { $0.id == MacSidebarItemsBuilder.settingsPanelPath }
    }

    // MARK: - The app's own pages

    /// The page a tab shows while the native home is on: where the app is when that is in this tab,
    /// and the tab's own page otherwise.
    func address(for item: NativeTabBarItem) -> String? {
        // Read where it is kept: this model's own copy follows it a turn of the run loop later.
        if let address = overlayState.currentPath, itemId(forPath: address) == item.id {
            return address
        }
        return item.sidebarItem?.navigationPath
    }

    /// The entry of the server's list of pages an address belongs to.
    ///
    /// With the native home on, a summary the home dashboard opens (Lights, Climate, Security) has
    /// an address of its own (`/light`) and no entry in the list. It is a view of the home
    /// dashboard there, so it belongs with it: opened from the Overview it stays in the Overview's
    /// tab, instead of being a page with no tab.
    func itemId(forPath path: String?) -> String? {
        guard let itemId = MacSidebarItemsBuilder.itemId(forPath: path) else {
            return nil
        }
        if isNativeHome, itemId != NativeHomePath.panel, NativeHomePath.viewPath(forAddress: path) != nil,
           !(mainItems + fixedItems + hiddenSidebarItems).contains(where: { $0.id == itemId }) {
            return NativeHomePath.panel
        }
        return itemId
    }

    /// The page the More tab shows once one was opened from its list, and what it is called.
    var morePage: (address: String?, title: String) {
        let address = overlayState.currentPath
        let itemId = itemId(forPath: address)
        let item = (mainItems + fixedItems + hiddenSidebarItems).first { $0.id == itemId }
        return (address, item?.title ?? address ?? "")
    }

    /// Opens the app's settings, where its servers are, over everything else: the profile asks for
    /// them from a page that may itself be presented (the More page's cover), which would hide them.
    func showServerSettings() {
        if isShowingMorePage {
            closeMorePage()
        }
        appCoordinator().done { coordinator in
            coordinator.dismissPresentedContent {
                // A sheet just taken down cannot be replaced in the same turn.
                DispatchQueue.main.async {
                    coordinator.showSettings()
                }
            }
        }
    }

    /// Takes the app back to the page it opens on: the first tab, with nothing pushed over it.
    func showRoot() {
        nativeHome.router.popToRoot()
        nativeHome.router.editor = nil
        nativeHome.router.areaSheet = nil
        if let first = tabItems.first(where: { $0.sidebarItem != nil }) {
            didSelect(first.tab)
        }
    }

    /// With no web frontend to say where it is, the app is on the selected tab's page until
    /// something moves it.
    private func moveToSelectedTabIfNowhere() {
        guard isNativeHome, overlayState.currentPath == nil, case let .panel(id) = selection,
              let path = tabItems.first(where: { $0.id == id })?.sidebarItem?.navigationPath else { return }
        overlayState.currentPath = path
    }

    func start() {
        sidebar.start()
    }

    func stop() {
        sidebar.stop()
    }

    // MARK: - Selection

    /// The tab bar's own taps.
    func didSelect(_ tab: NativeTabBarTab) {
        switch tab {
        case let .panel(id):
            selection = tab
            lastFrontendTab = tab
            sidebar.select(itemId: id)
        case .more:
            if selection == .more {
                moreShowsFrontend = false
            } else {
                selection = .more
                moreShowsFrontend = false
            }
        case .search, .assist:
            if tab == .search, isNativeHome, searchRoleItem?.kind == .search {
                // App Labs: the app's own search is a tab of its own, with its field in the bar.
                // Moved among the first tabs it is a plain button, with nothing to show as a tab:
                // it opens the search over the page instead, below.
                selection = .search
                return
            }
            if tab == .search {
                revealFrontend()
            }
            // Moving the selection there and back on the next turn is what makes SwiftUI un-highlight the tab.
            let previousTab = selection
            selection = tab
            let tapped = usesVerticalBar ? nil : tabItems.first { $0.tab == tab }
            perform(tab, sourceFrame: tapped.flatMap { locateTabButton($0.title, $0.id == searchRoleItem?.id) })
            DispatchQueue.main.async { [weak self] in
                guard let self, selection == tab else { return }
                selection = previousTab
            }
        }
    }

    /// App Labs: leaves the search tab for the tab it was opened from, for what a result opens to
    /// show there.
    func leaveSearch() {
        guard selection == .search else { return }
        if let lastFrontendTab, tabItems.contains(where: { $0.tab == lastFrontendTab }) || lastFrontendTab == .more {
            selection = lastFrontendTab
        } else {
            selection = tabItems.first?.sidebarItem.map { .panel(id: $0.id) } ?? .more
        }
    }

    /// An entry picked from the More list; `sourceFrame` is the row's window frame, for Assist to zoom out of.
    func open(_ item: NativeTabBarItem, sourceFrame: CGRect? = nil) {
        if tabItems.contains(where: { $0.id == item.id }) {
            didSelect(item.tab)
            return
        }
        switch item.kind {
        case let .panel(sidebarItem):
            open(sidebarItem)
        case .search:
            revealFrontend()
            perform(item.tab, sourceFrame: sourceFrame)
        case .assist:
            perform(item.tab, sourceFrame: sourceFrame)
        }
    }

    /// Search and Assist are actions of the window they are in, only the pages can have their own.
    func canOpenInNewWindow(_ item: NativeTabBarItem) -> Bool {
        item.sidebarItem?.navigationPath != nil && supportsMultipleWindows()
    }

    func openInNewWindow(_ item: NativeTabBarItem) {
        guard let path = item.sidebarItem?.navigationPath else { return }
        onOpenNewWindow(NewWindowPage(serverId: sidebar.server.identifier.rawValue, path: path))
    }

    /// A sidebar row: the More header's profile, notifications and Settings, or a page from the More list.
    func open(_ item: MacSidebarItem) {
        if tabItems.contains(where: { $0.id == item.id }) {
            didSelect(.panel(id: item.id))
            return
        }
        switch item.kind {
        case .notifications:
            // The app's own screen, over whichever tab is on screen: the native home presents it
            // from its pages, and over the web frontend it is the tab bar's to present.
            if isNativeHome {
                sidebar.select(itemId: item.id)
            } else {
                showsNotifications = true
            }
        case .profile where isNativeHome:
            // Over whatever is on screen, which stays where it is.
            nativeHome.router.isShowingProfile = true
        case .panel, .profile:
            selection = .more
            moreShowsFrontend = true
            lastFrontendTab = .more
            sidebar.select(itemId: item.id)
        }
    }

    /// The gear: Home Assistant Settings for those who can open it, otherwise the app's own settings.
    func openSettings(
        using presenter: AppSettingsPresenter?,
        zoomingFrom sourceID: String? = NativeTabBarViewModel.appSettingsTransitionID
    ) {
        // Home Assistant's settings have no native version yet, and the app's own are where the
        // native home is switched off: with it on, the gear always opens the app's.
        if let settings = settingsItem, !isNativeHome {
            open(settings)
        } else if let presenter {
            showAppSettings(using: presenter, zoomingFrom: sourceID)
        }
    }

    /// The presenter belongs to the scene the tab bar is showing in, so Settings opens in that window only.
    func showAppSettings(
        using presenter: AppSettingsPresenter,
        zoomingFrom sourceID: String? = NativeTabBarViewModel.appSettingsTransitionID
    ) {
        presenter.presentSettings(zoomingFrom: sourceID)
    }

    // MARK: - Servers

    var servers: [Server] {
        allServers()
    }

    var hasMultipleServers: Bool {
        servers.count > 1
    }

    var otherServers: [Server] {
        servers.filter { $0.identifier != sidebar.server.identifier }
    }

    func open(server: Server) {
        guard server.identifier != sidebar.server.identifier else { return }
        appCoordinator().done { $0.open(server: server) }
    }

    func open(serverIdentifier: Identifier<Server>) {
        guard let server = servers.first(where: { $0.identifier == serverIdentifier }) else { return }
        open(server: server)
    }

    // MARK: - Customisation

    /// Opens Customize Tabs, zooming out of the More tab's button when that is what was tapped.
    func showCustomize(zoomingFromButton: Bool) {
        customizeZoomsFromButton = zoomingFromButton
        showsCustomize = true
    }

    func moveItems(fromOffsets source: IndexSet, toOffset destination: Int) {
        var items = tabItems + moreItems
        items.move(fromOffsets: source, toOffset: destination)
        var extras = extras
        for (index, item) in items.enumerated() where item.sidebarItem == nil {
            extras.setPosition(index, of: item.kind)
        }
        saveExtras(extras)
        sidebar.reorderItems(to: items.compactMap { $0.sidebarItem?.id })
    }

    // MARK: - Visibility

    func canHide(_ item: NativeTabBarItem) -> Bool {
        guard let sidebarItem = item.sidebarItem else { return true }
        return mainItems.contains(where: { $0.id == sidebarItem.id }) && sidebar.canHide(sidebarItem)
    }

    func hide(_ item: NativeTabBarItem) {
        guard canHide(item) else { return }
        if let sidebarItem = item.sidebarItem {
            sidebar.hide(itemId: sidebarItem.id)
        } else {
            var extras = extras
            extras.setPosition(nil, of: item.kind)
            saveExtras(extras)
        }
    }

    func show(_ item: NativeTabBarItem) {
        if let sidebarItem = item.sidebarItem {
            sidebar.show(itemId: sidebarItem.id)
        } else if extras.position(of: item.kind) == nil {
            var extras = extras
            let visible = tabItems + moreItems
            for (index, visibleItem) in visible.enumerated() where visibleItem.sidebarItem == nil {
                extras.setPosition(index, of: visibleItem.kind)
            }
            extras.setPosition(visible.count, of: item.kind)
            saveExtras(extras)
        }
    }

    // MARK: - Private

    private func saveExtras(_ extras: NativeTabBarExtras) {
        self.extras = extras
        extrasStore.setExtras(extras, for: sidebar.server.identifier.rawValue)
        rebuild()
    }

    private func perform(_ tab: NativeTabBarTab, sourceFrame: CGRect?) {
        switch tab {
        case .search: onQuickSearch?()
        case .assist: onAssist?(sourceFrame)
        case .panel, .more: break
        }
    }

    private func rebuild() {
        var items = mainItems.map { NativeTabBarItem(kind: .panel($0)) }
        let extraKinds: [NativeTabBarItem.Kind] = [.search, .assist]
        let positioned = extraKinds
            .compactMap { kind in extras.position(of: kind).map { (kind: kind, position: $0) } }
            .sorted { $0.position < $1.position }
        for extra in positioned {
            items.insert(NativeTabBarItem(kind: extra.kind), at: min(extra.position, items.count))
        }
        let tabItems = Array(items.prefix(Self.maximumTabs))
        let moreItems = Array(items.dropFirst(Self.maximumTabs))
        let hiddenItems = hiddenSidebarItems.map { NativeTabBarItem(kind: .panel($0)) }
            + extraKinds.filter { extras.position(of: $0) == nil }.map { NativeTabBarItem(kind: $0) }

        if self.tabItems != tabItems {
            self.tabItems = tabItems
        }
        if self.moreItems != moreItems {
            self.moreItems = moreItems
        }
        if self.hiddenItems != hiddenItems {
            self.hiddenItems = hiddenItems
        }

        if case let .panel(id) = selection, !tabItems.contains(where: { $0.id == id }) {
            // The selected page left the bar: keep showing it, from More.
            selection = .more
            moreShowsFrontend = true
            lastFrontendTab = .more
        }
        syncSelectionWithCurrentPath()
        moveToSelectedTabIfNowhere()
    }

    /// Follows navigation inside the visible frontend.
    ///
    /// - Parameter didMove: whether this is the page changing, rather than the tabs.
    private func syncSelectionWithCurrentPath(didMove: Bool = false) {
        guard let itemId = itemId(forPath: currentPath) else { return }
        guard tabItems.contains(where: { $0.id == itemId }) else {
            // The app's own pages can move to one that has no tab (a link from a dashboard to the
            // home dashboard, kept in More): it shows where the pages without a tab do.
            if isNativeHome, didMove, selection != .more || !moreShowsFrontend {
                selection = .more
                moreShowsFrontend = true
                lastFrontendTab = .more
            }
            return
        }
        guard showsFrontend || isNativeHome else { return }
        // On the More tab's list, the tabs changing (a page promoted into the bar) is no reason to
        // leave it: only the app moving is.
        if isNativeHome, !didMove, selection == .more, !moreShowsFrontend { return }
        let tab = NativeTabBarTab.panel(id: itemId)
        guard selection != tab else { return }
        // App Labs: the search tab stays up over news of the page it was opened from.
        if selection == .search, tab == lastFrontendTab {
            return
        }
        selection = tab
        lastFrontendTab = tab
    }

    /// Puts the frontend back on screen where it last was, for navigation that happens outside the bar.
    private func revealFrontend() {
        guard !showsFrontend else { return }
        if case let .panel(id) = lastFrontendTab, tabItems.contains(where: { $0.id == id }) {
            selection = .panel(id: id)
        } else {
            selection = .more
            moreShowsFrontend = true
            lastFrontendTab = .more
        }
        syncSelectionWithCurrentPath()
    }

    private func showMoreList() {
        selection = .more
        moreShowsFrontend = false
    }

    /// Whether a page opened from the More tab's list is on screen.
    var isShowingMorePage: Bool {
        selection == .more && moreShowsFrontend
    }

    /// Goes back from a page opened from the More tab's list to the list.
    func closeMorePage() {
        showMoreList()
    }
}
