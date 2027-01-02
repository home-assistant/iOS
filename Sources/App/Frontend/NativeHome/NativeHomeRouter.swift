import Shared
import SwiftUI

/// Where the native dashboards are and what is presented over them: the page the app is on, the
/// stack of views pushed over it, the sheets, and the alert for what has no native version yet.
///
/// It decides where a tap that navigates leads. What there is to navigate between it asks its
/// data source. No web frontend stands behind it: what the app does not draw itself is said in
/// the alert, by name, and nothing else happens.
@MainActor
final class NativeHomeRouter: ObservableObject {
    /// The views pushed over the root, by path: views of the home dashboard, and views of the
    /// user's own dashboards as `/urlPath/viewId` routes.
    @Published var path: [String] = []
    /// The entity whose details are shown natively, over the dashboard.
    @Published var moreInfo: DashboardMoreInfoTarget?
    /// The camera shown in the app's player over the whole screen, out of the card that was tapped.
    @Published var camera: DashboardMoreInfoTarget?
    /// Assist, shown over the dashboard when asked for.
    @Published var assist: NativeHomeAssistRequest?
    /// An action waiting for a yes, to be asked about in an alert.
    @Published var confirmation: DashboardConfirmationRequest?
    /// Whether the server's notifications are shown, in a sheet over the dashboard.
    @Published var isShowingNotifications = false
    /// Whether the search is over the pages.
    @Published var isShowingSearch = false
    /// Whether the user's profile is shown, in a sheet over whatever is on screen.
    @Published var isShowingProfile = false
    /// Whether the home dashboard's editor is up, which its menu's "Edit overview" opens.
    @Published var isEditingHome = false
    /// Whether the security summary's editor is up, which its page's menu opens.
    @Published var isEditingSecurity = false
    /// The area whose editor is up, which its page's "Edit area" opens.
    @Published var editedArea: NativeHomeEditedArea?
    /// The dashboard whose editor is up, which its page's "Edit dashboard" opens.
    @Published var editedDashboard: NativeHomeEditedDashboard?
    /// What is being added to Home Assistant, in a sheet the bar's "+" opens.
    @Published var addition: NativeHomeAddition?
    /// Whether the map dashboard's overview (its people, devices and zones) is up, in a sheet of
    /// the map's own. What is presented over the pages is presented from that sheet meanwhile.
    @Published var isShowingMapOverview = false
    /// Whether the app's settings are over the pages, with Home Assistant's own among them: what a
    /// page of those settings asks to present is presented over them instead.
    @Published var isCoveredBySettings = false {
        didSet {
            // An entity a link to the settings named, once they are up to show it over.
            if isCoveredBySettings, let entityId = pendingSettingsDetails {
                pendingSettingsDetails = nil
                DispatchQueue.main.async { [weak self] in
                    self?.context.perform(.moreInfo(entityId: entityId))
                }
            }
        }
    }

    /// An entity whose details a link to the settings' first page asked for, shown once the
    /// settings are up.
    private var pendingSettingsDetails: String?
    /// The bell the notifications were asked for from, as a transition source: they grow out of
    /// it and close back into it. `nil` when they were asked for some other way.
    var notificationsSourceID: String?
    /// What was asked for that has no native version yet, to be said in an alert.
    @Published var unsupportedAction: NativeHomeUnsupportedAction?
    /// The view shown in a sheet over the dashboard: an area, out of its tile on the overview.
    @Published var areaSheet: NativeHomeSheet? {
        didSet {
            if areaSheet != oldValue {
                closesAreaSheetAfterEditor = false
            }
            if areaSheet == nil, !sheetPath.isEmpty {
                sheetPath = []
            }
        }
    }

    /// The screens pushed inside that sheet.
    @Published var sheetPath: [String] = []

    /// The automation, script or scene whose editor is up. It is over the whole screen, wherever it
    /// was opened from: a sheet over the pages and the app's settings among them.
    @Published var editor: NativeHomeSheet? {
        didSet {
            guard editor == nil else {
                return
            }
            if !editorPath.isEmpty {
                editorPath = []
            }
            if closesAreaSheetAfterEditor {
                areaSheet = nil
            }
        }
    }

    /// Whether the area in the sheet was deleted while an editor was over it: closing the sheet then
    /// would take the editor down with what is not saved, so it closes after it.
    private var closesAreaSheetAfterEditor = false

    /// The screens pushed inside that editor.
    @Published var editorPath: [String] = []

    /// The page the app is on, as its address on the server (`/home`, `/lovelace/rooms`): the tab
    /// that is selected, or where a tap or a link led from there. Whoever hosts the native
    /// dashboards keeps it, since the tabs are theirs; ``move(to:)`` asks them to change it.
    var address: String?
    /// Changes the page the app is on, which is the host's to keep.
    var onMove: ((String) -> Void)?
    /// Opens the app's settings, where Home Assistant's settings are listed: what the settings'
    /// first page (`/config`, `/config/dashboard`) is in the app.
    var onOpenSettings: (() -> Void)?
    /// Whether the page the app is on is on screen, which the host knows, since the tabs are
    /// theirs: it is not while the More tab's list is up, or the search. Nothing shows the screens
    /// pushed over a page that is not on screen. `nil` for a host whose page always is.
    var isPageOnScreen: (() -> Bool)?

    /// The addresses of the settings' first page.
    private static let settingsAddresses: Set<String> = ["/config", "/config/", "/config/dashboard"]

    /// Whether an address is the settings' first page, or one the frontend sends there
    /// (`/config/customize`, gone since 2021.12).
    static func isSettingsFirstPage(_ address: String) -> Bool {
        settingsAddresses.contains(address) || settingsAddresses.contains(FrontendAddressResolver.resolve(address))
    }

    weak var dataSource: NativeHomeRouterDataSource?

    private let context: DashboardContext
    /// The view the frontend was on before there was a dashboard to show it in.
    private var pendingViewPath: String?
    /// A page asked for before the server's pages were known, gone to once they are, and whether
    /// to say it has no native version.
    private var pendingAddress: (address: String, sayingWhatIsMissing: Bool)?
    /// An entity whose details were asked for before the server's pages were known.
    private var pendingDetails: String?

    /// - Parameter context: the dashboards' context, which knows what was last tapped: what a
    ///   sheet grows out of.
    init(context: DashboardContext) {
        self.context = context
    }

    /// The pages of the dashboards that are swiped between, by the namespace of what they are in:
    /// the tabs, or a sheet over them.
    var pageSources: [Namespace.ID: NativeDashboardPageSources] = [:]

    /// The namespace the card that was tapped is a transition source in.
    ///
    /// - Parameter namespace: that of what the card is in: the tabs, or a sheet over them.
    func cardNamespace(in namespace: Namespace.ID) -> Namespace.ID {
        pageSources[namespace]?.current ?? namespace
    }

    /// A binding to a part of where the user is, for the stack or sheet that shows it.
    func binding<Value>(_ keyPath: ReferenceWritableKeyPath<NativeHomeRouter, Value>) -> Binding<Value> {
        Binding(
            get: { self[keyPath: keyPath] },
            set: { self[keyPath: keyPath] = $0 }
        )
    }

    /// Where the user is now, to be compared with where they are later.
    var place: NativeHomePlace {
        NativeHomePlace(
            address: address,
            path: path,
            areaSheet: areaSheet,
            sheetPath: sheetPath,
            editor: editor,
            editorPath: editorPath,
            isPageOnScreen: isPageOnScreen?() ?? true,
            presented: [
                moreInfo != nil,
                camera != nil,
                assist != nil,
                confirmation != nil,
                unsupportedAction != nil,
                editedArea != nil,
                editedDashboard != nil,
                addition != nil,
                isEditingHome,
                isEditingSecurity,
                isShowingNotifications,
                isShowingSearch,
                isShowingProfile,
                isShowingMapOverview,
                isCoveredBySettings,
            ]
        )
    }

    // MARK: - The stack

    /// The view the native home is showing, as a path of the home dashboard.
    var currentViewPath: String {
        // Screens of the user's own dashboards and settings pages pushed on the same stack are not
        // views of the home.
        path.last { !NativeHomePath.isDashboardRoute($0) && NativeSettingsPage(route: $0) == nil }
            ?? NativeHomePath.overview
    }

    /// Takes every pushed screen off the stack.
    func popToRoot() {
        if !path.isEmpty {
            path = []
        }
    }

    /// Takes the screens of the user's own dashboards off the stack, leaving the home's views.
    func popDashboardRoutes() {
        if path.contains(where: NativeHomePath.isDashboardRoute) {
            path.removeAll(where: NativeHomePath.isDashboardRoute)
        }
    }

    /// Shows the view of the home dashboard the app moved to from outside it (a tab, a link, a
    /// notification).
    func show(viewPath: String) {
        guard let dataSource, dataSource.hasDashboard else {
            // Not generated yet: the view is opened as soon as there is a dashboard to find it in.
            pendingViewPath = viewPath
            return
        }
        guard viewPath != currentViewPath else {
            return
        }
        if isOverview(viewPath) {
            path = []
        } else if dataSource.hasView(atPath: viewPath) {
            path = [viewPath]
        }
    }

    /// The home dashboard was generated again: views that are gone leave the stack, and the view
    /// that was waiting for a dashboard is shown.
    func dashboardDidChange() {
        guard let dataSource else {
            return
        }
        // An area that was removed takes its view with it. A settings page is not a view: it stays.
        let remaining = path.filter {
            NativeHomePath.isDashboardRoute($0) || NativeSettingsPage(route: $0) != nil || dataSource
                .hasView(atPath: $0)
        }
        if remaining != path {
            path = remaining
        }
        // So does the sheet of an area another device removed.
        if let route = areaSheet?.route, route.hasPrefix(NativeHomePath.areaViewPrefix),
           !dataSource.hasView(atPath: route) {
            leaveArea(String(route.dropFirst(NativeHomePath.areaViewPrefix.count)))
        }
        if let viewPath = pendingViewPath {
            pendingViewPath = nil
            show(viewPath: viewPath)
        }
        guard dataSource.knowsThePages else {
            return
        }
        if let pending = pendingAddress {
            pendingAddress = nil
            go(to: pending.address, sayingWhatIsMissing: pending.sayingWhatIsMissing)
        }
        if let entityId = pendingDetails {
            pendingDetails = nil
            showDetails(of: entityId)
        }
    }

    /// Leaves the page of an area that was deleted, wherever it is up: on the stack, or in a sheet
    /// out of its card.
    func leaveArea(_ areaId: String) {
        let viewPath = NativeHomePath.areaViewPrefix + areaId
        path.removeAll { $0 == viewPath }
        sheetPath.removeAll { $0 == viewPath }
        editorPath.removeAll { $0 == viewPath }
        if areaSheet?.route == viewPath {
            if editor == nil {
                areaSheet = nil
            } else {
                closesAreaSheetAfterEditor = true
            }
        }
    }

    /// Shows another view of one of the user's dashboards in the place of one, wherever that one is
    /// up: pushed on a stack, or as the page the app is on.
    ///
    /// - Parameter viewPath: the view to replace, as the address it was opened by has it: `nil` when
    ///   that names the dashboard alone.
    func replaceView(_ viewPath: String?, with newViewId: String, ofDashboard urlPath: String) {
        let route = NativeHomePath.route(urlPath: urlPath, viewId: viewPath)
        let newRoute = NativeHomePath.route(urlPath: urlPath, viewId: newViewId)
        if editorPath.contains(route) {
            editorPath = editorPath.map { $0 == route ? newRoute : $0 }
        } else if sheetPath.contains(route) {
            sheetPath = sheetPath.map { $0 == route ? newRoute : $0 }
        } else if path.contains(route) {
            path = path.map { $0 == route ? newRoute : $0 }
        } else if path.isEmpty, case .dashboard(urlPath, _) = dataSource?.location(forAddress: address) {
            // Moving takes what is pushed over the page away, so it is left alone under a page
            // that was opened from the editor.
            move(to: newRoute)
        }
    }

    private func isOverview(_ viewPath: String) -> Bool {
        viewPath == NativeHomePath.overview || viewPath == dataSource?.overviewViewId
    }

    /// Whether the page the app is on is the home dashboard.
    private var isHomeRoot: Bool {
        address.flatMap { NativeHomePath.viewPath(forAddress: $0) } != nil
    }

    /// Whether the page the app is on is one of the user's own dashboards.
    private var isOnUserDashboard: Bool {
        if case .dashboard = dataSource?.location(forAddress: address) {
            return true
        }
        return false
    }

    // MARK: - The page the app is on

    /// Takes the app to another page, by its address.
    func move(to address: String) {
        onMove?(address)
    }

    /// The app moved to another page. A sheet is over the home dashboard: when the app leaves it
    /// (a tab, a link, a notification), the sheet goes. An editor goes with whatever page it was
    /// opened from.
    func didMove(to address: String?) {
        // Only when there is one: setting it says that something changed, to everything drawn from
        // the router, and the app moves on every swipe between the views of a dashboard.
        if editor != nil, let previous = self.address, let address, previous != address {
            editor = nil
        }
        self.address = address
        guard areaSheet != nil, let address else {
            return
        }
        if case .home = dataSource?.location(forAddress: address) {
            return
        }
        areaSheet = nil
    }

    /// Goes where something outside the dashboards asked for: a link, a notification, a
    /// shortcut. The page becomes the one the app is on when it is one the app draws; any other
    /// is said to have no native version yet.
    func open(address: String) {
        go(to: address, sayingWhatIsMissing: true)
    }

    /// Goes back to the page the app was on when it was last closed, when it is one the app draws.
    /// Nobody asked for that page just now, so one with no native version is not said: the app
    /// stays on the page it opens on.
    func restore(address: String) {
        go(to: address, sayingWhatIsMissing: false)
    }

    /// Leaves out the page that waits for the server's pages to be known, for a link to the page the
    /// app opens on.
    func forgetPendingAddress() {
        pendingAddress = nil
    }

    /// Shows an entity's details over the page the app is on, once the server's pages are known.
    func showDetails(of entityId: String) {
        guard dataSource?.knowsThePages == true else {
            pendingDetails = entityId
            return
        }
        context.perform(.moreInfo(entityId: entityId))
    }

    /// The entity a link names to show the details of over its page.
    static func entityId(inAddress address: String) -> String? {
        URLComponents(string: address)?.queryItems?
            .first { $0.name == AppConstants.QueryItems.openMoreInfoDialog.rawValue }?.value
    }

    private func go(to asked: String, sayingWhatIsMissing: Bool) {
        // Before the server's pages are known, a page cannot be told from one with no native
        // version: it is gone to once they are.
        guard dataSource?.knowsThePages == true else {
            pendingAddress = (asked, sayingWhatIsMissing)
            return
        }
        // A My Home Assistant link is somewhere else's address: it is gone to in its place.
        if let link = MyLink(address: asked) {
            open(myLink: link, sayingWhatIsMissing: sayingWhatIsMissing)
            return
        }
        show(asked, sayingWhatIsMissing: sayingWhatIsMissing)
    }

    /// Goes to the page at an address, once the server's pages are known. A page of the server's
    /// own (a dashboard, the profile) is gone to by the address as it came; a settings page is
    /// found where the frontend would end on from it, by its redirects and older spellings.
    private func show(_ address: String, sayingWhatIsMissing: Bool) {
        let page = address.split(whereSeparator: { $0 == "?" || $0 == "#" }).first.map(String.init) ?? address
        // A link can name an entity whose details to open over the page.
        let entityId = Self.entityId(inAddress: address)
        Task { [weak self] in
            guard let self, let dataSource else {
                return
            }
            switch dataSource.location(forAddress: page) {
            case .home, .web, .energy, .map, .calendar, .mediaBrowser, .profile:
                moveClosingWhatIsPresented(to: page)
            case .history, .logbook, .todo:
                // Its query is what the page shows.
                moveClosingWhatIsPresented(to: address)
            case let .dashboard(urlPath, viewPath):
                if !dataSource.isDashboardLoaded(urlPath: urlPath) {
                    await dataSource.loadDashboard(urlPath: urlPath)
                }
                // Read, it may turn out to be the map.
                guard dataSource.shownView(urlPath: urlPath, viewPath: viewPath) != nil
                    || dataSource.hasNoViews(urlPath: urlPath)
                    || dataSource.location(forAddress: page) == .map else {
                    if sayingWhatIsMissing {
                        present(unsupported: L10n.NativeHome.Unsupported.page(page))
                    }
                    return
                }
                moveClosingWhatIsPresented(to: page)
            case nil:
                // The settings' first page is the app's settings.
                if Self.isSettingsFirstPage(page), dataSource.isAdmin, sayingWhatIsMissing {
                    dismissAll()
                    pendingSettingsDetails = entityId
                    onOpenSettings?()
                    return
                }
                // One of the settings' pages the app draws (a link to the logs, the developer
                // tools, a device): pushed over the page the app is on, with the entity the link
                // names over it. The address is read in full: a registries' page reads its query.
                if let settingsPage = NativeSettingsPage(
                    address: address,
                    loadedComponents: context.hass.components
                ), dataSource.isAdmin {
                    dismissAll()
                    push(route: settingsPage.route)
                    if let entityId {
                        context.perform(.moreInfo(entityId: entityId))
                    }
                    return
                }
                if sayingWhatIsMissing {
                    present(unsupported: L10n.NativeHome.Unsupported.page(page))
                }
                return
            }
            if let entityId {
                context.perform(.moreInfo(entityId: entityId))
            }
        }
    }

    // MARK: - My Home Assistant links

    /// Goes where a My Home Assistant link leads on this server, as the frontend's own redirect
    /// page would: to the page it names when the server runs what the page needs and the user may
    /// see it, to the app's settings for the link to the app's own. A link that leads nowhere is
    /// said to, in the frontend's words.
    func open(myLink link: MyLink, sayingWhatIsMissing: Bool = true) {
        switch MyLinkResolver.resolve(link, loadedComponents: context.hass.components) {
        case let .destination(destination):
            // The settings are an administrator's, and what leaves the frontend (the end of an
            // integration's sign-in) is not a page.
            guard !destination.leavesFrontend, !destination.requiresAdmin || dataSource?.isAdmin == true else {
                if sayingWhatIsMissing {
                    present(unsupported: L10n.NativeHome.Unsupported.page(destination.address))
                }
                return
            }
            go(to: destination.address, sayingWhatIsMissing: sayingWhatIsMissing)
        case .appConfiguration:
            dismissAll()
            onOpenSettings?()
        case let .failure(failure):
            if sayingWhatIsMissing {
                unsupportedAction = NativeHomeUnsupportedAction(
                    message: NativeHomeWords.current.dashboards.myLinks.message(for: failure),
                    title: L10n.NativeHome.MyLink.title
                )
            }
        }
    }

    private func moveClosingWhatIsPresented(to address: String) {
        dismissAll()
        move(to: address)
    }

    /// Takes down everything presented over the pages, for something that takes the screen over.
    func dismissAll() {
        moreInfo = nil
        camera = nil
        editor = nil
        areaSheet = nil
        isShowingNotifications = false
        isShowingSearch = false
        isShowingProfile = false
        isShowingMapOverview = false
        assist = nil
        confirmation = nil
        closeEditors()
    }

    /// Takes down what a page presents over itself (an entity's details, the notifications, the
    /// search, an editor) before a screen is pushed onto the page: pushed under a sheet, it would not be seen
    /// until the sheet was closed.
    private func closeWhatCoversThePage() {
        moreInfo = nil
        isShowingNotifications = false
        isShowingSearch = false
        isShowingProfile = false
        closeEditors()
    }

    /// Closes the sheet over the pages, for something presented over the pages in its place. Under
    /// an editor the sheet stays: closed, it would take the editor over it along.
    func closeAreaSheet() {
        if editor == nil {
            areaSheet = nil
        }
    }

    private func closeEditors() {
        isEditingHome = false
        isEditingSecurity = false
        editedArea = nil
        editedDashboard = nil
        addition = nil
    }

    // MARK: - Where a tap leads

    /// Follows a `navigate` action: to a view of the home dashboard, a view of one of the user's
    /// dashboards, or a page of the server's that may have no native version.
    ///
    /// An area opens in a sheet out of its card, on the home dashboard and on a dashboard of the
    /// user's alike. From a section's heading it is pushed like any other view: the heading shows
    /// a chevron, which is what a push looks like.
    func navigate(to navigationPath: String, from origin: DashboardNavigationOrigin = .card) {
        guard let viewPath = NativeHomePath.viewPath(forNavigationPath: navigationPath),
              dataSource?.hasView(atPath: viewPath) == true else {
            // A path with no slash is a view of the home dashboard the native home does not draw.
            openPage(navigationPath.hasPrefix("/") ? navigationPath : "/\(NativeHomePath.panel)/\(navigationPath)")
            return
        }
        closeWhatCoversThePage()
        if let covering {
            // From inside a sheet or an editor: the overview is what they are over, and anything
            // else is pushed inside them.
            if isOverview(viewPath) {
                editor = nil
                areaSheet = nil
            } else if viewPath != self[keyPath: covering.path].last ?? covering.route {
                self[keyPath: covering.path].append(viewPath)
            }
        } else if isHomeRoot {
            if isOverview(viewPath) {
                path = []
            } else if NativeHomePath.areaId(forViewPath: viewPath) != nil, origin != .heading {
                presentSheet(route: viewPath)
            } else if viewPath != currentViewPath {
                path.append(viewPath)
            }
        } else if isOverview(viewPath) {
            // From another dashboard, the overview is the home tab's root, not a screen to push.
            move(to: "/\(NativeHomePath.panel)")
        } else if NativeHomePath.areaId(forViewPath: viewPath) != nil, origin != .heading, isOnUserDashboard {
            // An area's card on one of the user's dashboards (one of their own made by the home's
            // strategy has the home's cards) opens its area as it does on the home: in a sheet,
            // out of the card.
            presentSheet(route: viewPath)
        } else {
            path.append(viewPath)
        }
    }

    /// Goes to a page of the server's. A view of one of the user's dashboards is pushed over the
    /// screen the tap came from. Any other page (settings, repairs, energy) has no native version
    /// yet, which is said: nothing stands in for it.
    func openPage(_ asked: String) {
        // A My Home Assistant link is somewhere else's address: it is gone to in its place.
        if let link = MyLink(address: asked) {
            open(myLink: link, sayingWhatIsMissing: true)
            return
        }
        openServerPage(asked)
    }

    /// Goes to a page of the server's that is not a My Home Assistant link. A settings page is
    /// found where the frontend would end on from the address, by its redirects and older
    /// spellings; any other page is gone to by the address as it came.
    private func openServerPage(_ path: String) {
        let address = path.split(separator: "?", maxSplits: 1).first.map(String.init) ?? path
        // The settings' first page is the app's settings.
        if Self.isSettingsFirstPage(address), dataSource?.isAdmin == true, let onOpenSettings {
            dismissAll()
            onOpenSettings()
            return
        }
        // One of the settings' pages the app draws: pushed over the screen it was opened from. The
        // address is read in full: a registries' page reads its query (`?domain=`).
        if let page = NativeSettingsPage(address: path, loadedComponents: context.hass.components),
           dataSource?.isAdmin == true {
            push(route: page.route)
            return
        }
        switch dataSource?.location(forAddress: address) {
        case .web, .energy, .map, .calendar, .mediaBrowser, .profile:
            // A page of its own (a site in the sidebar or an add-on's interface among them): the
            // app moves to it.
            moveClosingWhatIsPresented(to: address)
            return
        case .history, .logbook, .todo:
            // Its query is what the page shows.
            moveClosingWhatIsPresented(to: path)
            return
        default:
            break
        }
        guard let dataSource,
              case let .dashboard(urlPath, viewPath) = dataSource.location(forAddress: address) else {
            present(unsupported: L10n.NativeHome.Unsupported.page(address))
            return
        }
        Task { [weak self] in
            guard let self else {
                return
            }
            // A dashboard nothing has shown yet has to be read to know whether it can be drawn.
            if !dataSource.isDashboardLoaded(urlPath: urlPath) {
                await dataSource.loadDashboard(urlPath: urlPath)
            }
            // Read, it may turn out to be the map, which is a page of its own.
            if dataSource.location(forAddress: address) == .map {
                moveClosingWhatIsPresented(to: address)
                return
            }
            let view = dataSource.shownView(urlPath: urlPath, viewPath: viewPath)
            if view != nil || dataSource.hasNoViews(urlPath: urlPath) {
                let route = NativeHomePath.route(urlPath: urlPath, viewId: view?.id)
                closeWhatCoversThePage()
                let stack = covering?.path ?? \.path
                if self[keyPath: stack].last != route {
                    self[keyPath: stack].append(route)
                }
            } else {
                present(unsupported: L10n.NativeHome.Unsupported.page(address))
            }
        }
    }

    /// Pushes a screen over the one on top: inside the editor or the sheet when one is up. An
    /// editor opens over the whole screen instead, unless another one is up. A page whose stack is
    /// its own (energy, the map, a built-in page the app draws) has nothing that shows the pushed
    /// screens, so the screen opens in a sheet over it instead. So it does while the page is not on
    /// screen at all (a link followed from the More tab's list, which closed the page that was
    /// over it): the sheet is over what the user is looking at, where the stack would stay unseen
    /// until the page was opened again.
    private func push(route: String) {
        closeWhatCoversThePage()
        if editor == nil, NativeSettingsPage(route: route)?.isAutomationEditor == true {
            presentEditor(route: route)
        } else if let covering {
            if self[keyPath: covering.path].last ?? covering.route != route {
                self[keyPath: covering.path].append(route)
            }
        } else if !pageShowsPushedScreens || isPageOnScreen?() == false {
            areaSheet = NativeHomeSheet(route: route, sourceID: nil)
        } else if path.last != route {
            path.append(route)
        }
    }

    /// Opens the editor of an automation, a script or a scene over the whole screen, for a page that
    /// leads to it from a stack of its own: an entity's details, or the app's settings.
    ///
    /// - Parameter initialConfig: what a new one starts with, when it is made from another or from a
    ///   blueprint.
    func openEditor(_ route: AutomationsRoute, initialConfig: HADashboardValue? = nil) {
        closeWhatCoversThePage()
        presentEditor(route: NativeSettingsPage.automations(route).route, initialConfig: initialConfig)
    }

    private func presentEditor(route: String, initialConfig: HADashboardValue? = nil) {
        editor = NativeHomeSheet(route: route, sourceID: nil, initialConfig: initialConfig)
    }

    /// What is over the pages with a stack of its own, an editor before the sheet it may be over:
    /// its root, and the screens pushed inside it.
    private var covering: (route: String, path: ReferenceWritableKeyPath<NativeHomeRouter, [String]>)? {
        if let editor {
            return (editor.route, \.editorPath)
        }
        return areaSheet.map { ($0.route, \.sheetPath) }
    }

    /// Whether the page the app is on shows the screens pushed on ``path``: the home dashboard, the
    /// user's dashboards and the web pages do.
    private var pageShowsPushedScreens: Bool {
        switch dataSource?.location(forAddress: address) {
        case .home, .dashboard, .web: true
        default: false
        }
    }

    // MARK: - What is presented

    /// Shows an entity's details natively, growing out of what was tapped.
    func presentMoreInfo(entityId: String) {
        afterTheTap { router in
            router.moreInfo = DashboardMoreInfoTarget(entityId: entityId, sourceID: router.context.lastTapSource)
        }
    }

    /// Shows a camera in the app's player, growing out of what was tapped.
    func presentCamera(entityId: String) {
        afterTheTap { router in
            // Asked for from an entity's details (a camera among a device's entities), the
            // player takes their place: a page cannot present it under the sheet it already shows.
            router.moreInfo = nil
            router.camera = DashboardMoreInfoTarget(entityId: entityId, sourceID: router.context.lastTapSource)
        }
    }

    /// Says what was asked for and has no native version yet.
    func present(unsupported message: String) {
        unsupportedAction = NativeHomeUnsupportedAction(message: message)
    }

    /// Says that something the app offers a way to has no native version yet, by its name.
    func present(unavailable name: String) {
        present(unsupported: L10n.NativeHome.Unsupported.feature(name))
    }

    /// Opens a view in a sheet over the dashboard, growing out of what was tapped.
    private func presentSheet(route: String) {
        afterTheTap { router in
            router.areaSheet = NativeHomeSheet(route: route, sourceID: router.context.lastTapSource)
        }
    }

    /// Runs once the tap has been dealt with all the way up. What was tapped names itself
    /// alongside the tap, not before it, and a sheet has to know what to grow out of.
    private func afterTheTap(_ present: @escaping @MainActor (NativeHomeRouter) -> Void) {
        DispatchQueue.main.async { [weak self] in
            guard let self else {
                return
            }
            present(self)
        }
    }
}
