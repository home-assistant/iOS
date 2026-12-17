import Shared
import SwiftUI

/// Where the native dashboards are and what is presented over them: the stack of pushed views,
/// the sheets, and the alert for what cannot be done natively.
///
/// It decides where a tap that navigates leads. What there is to navigate between it asks its
/// data source; what is not drawn natively it hands to the frontend.
@MainActor
final class NativeHomeRouter: ObservableObject {
    /// The views pushed over the root, by path: views of the home dashboard, and views of the
    /// user's own dashboards as `/urlPath/viewId` routes.
    @Published var path: [String] = []
    /// The entity whose details are shown natively, over the dashboard.
    @Published var moreInfo: DashboardMoreInfoTarget?
    /// A page of the frontend with no native version, shown in a sheet over the dashboard.
    @Published var webPage: NativeHomeWebPage?
    /// Whether the server's notifications are shown, in a sheet over the dashboard.
    @Published var isShowingNotifications = false
    /// What a tap asked for that cannot be done natively, to be said in an alert.
    @Published var unsupportedAction: NativeHomeUnsupportedAction?
    /// The view shown in a sheet over the dashboard: an area, out of its tile on the overview.
    @Published var areaSheet: NativeHomeSheet? {
        didSet {
            if areaSheet == nil, !sheetPath.isEmpty {
                sheetPath = []
            }
        }
    }

    /// The screens pushed inside that sheet.
    @Published var sheetPath: [String] = []
    /// The address of the view of a user's dashboard whose web version was asked for, which the
    /// native view stays off for as long as the frontend is on it.
    @Published private(set) var webVersionPath: String?

    /// Where the frontend is, as whoever hosts the native home last saw it.
    var frontendPath: String? {
        didSet {
            // The web version of a view is shown until the frontend leaves that view.
            if webVersionPath != nil, webVersionPath != frontendPath {
                webVersionPath = nil
            }
        }
    }

    weak var dataSource: NativeHomeRouterDataSource?

    private let context: DashboardContext
    private let frontend: NativeHomeFrontendBridge
    /// The view the frontend was on before there was a dashboard to show it in.
    private var pendingViewPath: String?

    /// What the paths of the home dashboard's area views start with.
    private static let areaViewPrefix = "areas-"

    /// - Parameter context: the dashboards' context, which knows what was last tapped: what a
    ///   sheet grows out of.
    init(context: DashboardContext, frontend: NativeHomeFrontendBridge) {
        self.context = context
        self.frontend = frontend
    }

    /// A binding to a part of where the user is, for the stack or sheet that shows it.
    func binding<Value>(_ keyPath: ReferenceWritableKeyPath<NativeHomeRouter, Value>) -> Binding<Value> {
        Binding(
            get: { self[keyPath: keyPath] },
            set: { self[keyPath: keyPath] = $0 }
        )
    }

    // MARK: - The stack

    /// The view the native home is showing, as a path of the home dashboard.
    var currentViewPath: String {
        // Screens of the user's own dashboards pushed on the same stack are not views of the home.
        path.last { !NativeHomePath.isDashboardRoute($0) } ?? NativeHomePath.overview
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

    /// Shows the view the frontend moved to, when it moved on its own (a link, a notification).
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
        // An area that was removed takes its view with it.
        let remaining = path.filter { NativeHomePath.isDashboardRoute($0) || dataSource.hasView(atPath: $0) }
        if remaining != path {
            path = remaining
        }
        if let viewPath = pendingViewPath {
            pendingViewPath = nil
            show(viewPath: viewPath)
        }
    }

    private func isOverview(_ viewPath: String) -> Bool {
        viewPath == NativeHomePath.overview || viewPath == dataSource?.overviewViewId
    }

    /// Whether the frontend underneath is on the home dashboard.
    private var isHomeRoot: Bool {
        (frontendPath ?? dataSource?.launchPath).flatMap { NativeHomePath.viewPath(forFrontendPath: $0) } != nil
    }

    // MARK: - Where the frontend is

    /// Where the frontend is, unless the user asked to see the web version of that very view.
    func nativeLocation(forFrontendPath frontendPath: String?) -> NativeDashboardLocation? {
        guard let frontendPath, frontendPath != webVersionPath else {
            return nil
        }
        return dataSource?.location(forFrontendPath: frontendPath)
    }

    /// The frontend moved. A sheet is over the home dashboard: when the frontend leaves it (a
    /// link, a notification), the sheet goes.
    func frontendDidMove(to path: String?) {
        guard areaSheet != nil, let path else {
            return
        }
        if case .home = dataSource?.location(forFrontendPath: path) {
            return
        }
        areaSheet = nil
    }

    /// Lets the web frontend show the view it is on, for a view the native renderer does not do
    /// justice to. It lasts until the frontend moves to another view.
    func showWebVersion(urlPath: String, viewId: String, isRoot: Bool) {
        if isRoot {
            webVersionPath = frontendPath
        } else {
            // A pushed screen is not where the frontend is: it is taken there first.
            let path = "/\(urlPath)/\(viewId)"
            webVersionPath = path
            popToRoot()
            frontend.open(path: path)
        }
    }

    // MARK: - Where a tap leads

    /// Follows a `navigate` action: to a view of the home dashboard, a view of one of the user's
    /// dashboards, or a page of the frontend.
    func navigate(to navigationPath: String) {
        guard let viewPath = NativeHomePath.viewPath(forNavigationPath: navigationPath),
              dataSource?.hasView(atPath: viewPath) == true else {
            // A path with no slash is a view of the home dashboard the native home does not draw.
            openPage(navigationPath.hasPrefix("/") ? navigationPath : "/\(NativeHomePath.panel)/\(navigationPath)")
            return
        }
        if let areaSheet {
            // From inside a sheet: the overview is what the sheet is over, and anything else is
            // pushed inside it.
            if isOverview(viewPath) {
                self.areaSheet = nil
            } else if viewPath != sheetPath.last ?? areaSheet.route {
                sheetPath.append(viewPath)
            }
        } else if isHomeRoot {
            if isOverview(viewPath) {
                path = []
            } else if viewPath.hasPrefix(Self.areaViewPrefix) {
                presentSheet(route: viewPath)
            } else if viewPath != currentViewPath {
                path.append(viewPath)
            }
        } else if isOverview(viewPath) {
            // From another dashboard, the overview is the home tab's root, not a screen to push.
            frontend.open(path: "/\(NativeHomePath.panel)")
        } else {
            path.append(viewPath)
        }
    }

    /// Goes to a page of the frontend. A view of one of the user's dashboards is pushed over the
    /// screen the tap came from. Any other page (settings, repairs, energy) has no native version
    /// and opens in a sheet over the dashboard, which stays where it is.
    func openPage(_ path: String) {
        let address = path.split(separator: "?", maxSplits: 1).first.map(String.init) ?? path
        guard let dataSource,
              case let .dashboard(urlPath, viewPath) = dataSource.location(forFrontendPath: address) else {
            presentWebPage(path)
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
            if let view = dataSource.userView(urlPath: urlPath, viewPath: viewPath) {
                let route = NativeHomePath.route(urlPath: urlPath, viewId: view.id)
                if areaSheet != nil {
                    if sheetPath.last != route {
                        sheetPath.append(route)
                    }
                } else if self.path.last != route {
                    self.path.append(route)
                }
            } else {
                presentWebPage(path)
            }
        }
    }

    /// The page in the sheet moved. A sheet is for pages with no native version: when what it
    /// shows becomes a dashboard the app draws itself, it has no business showing it, and closes.
    func webPageDidNavigate(to path: String) {
        guard webPage != nil else {
            return
        }
        switch dataSource?.location(forFrontendPath: path) {
        case .home:
            webPage = nil
        case let .dashboard(urlPath, viewPath):
            if dataSource?.userView(urlPath: urlPath, viewPath: viewPath) != nil {
                webPage = nil
            }
        case nil:
            break
        }
    }

    // MARK: - What is presented

    /// Shows an entity's details natively, growing out of what was tapped.
    func presentMoreInfo(entityId: String) {
        afterTheTap { router in
            router.moreInfo = DashboardMoreInfoTarget(entityId: entityId, sourceID: router.context.lastTapSource)
        }
    }

    /// Says what a tap asked for and the native view cannot do.
    func present(unsupported message: String) {
        unsupportedAction = NativeHomeUnsupportedAction(message: message)
    }

    /// Opens the frontend's dialog for an entity, over the page the native home is showing, for
    /// what the native details leave to it: the logbook and the entity's settings. It is only ever
    /// asked for by name, from the details' own button.
    func openFrontendMoreInfo(entityId: String) {
        moreInfo = nil
        // The frontend's dialog opens on the page underneath, which a sheet would cover.
        areaSheet = nil
        // On the home dashboard the native stack can be a step ahead of the frontend; on a
        // dashboard of the user's the frontend's address is the view on screen.
        let page = frontendPath.flatMap { NativeHomePath.viewPath(forFrontendPath: $0) == nil ? $0 : nil }
            ?? NativeHomePath.frontendPath(forViewPath: currentViewPath)
        frontend.open(path: "\(page)?\(AppConstants.QueryItems.openMoreInfoDialog.rawValue)=\(entityId)")
    }

    /// Opens a view in a sheet over the dashboard, growing out of what was tapped.
    private func presentSheet(route: String) {
        afterTheTap { router in
            router.areaSheet = NativeHomeSheet(route: route, sourceID: router.context.lastTapSource)
        }
    }

    private func presentWebPage(_ path: String) {
        afterTheTap { router in
            router.webPage = NativeHomeWebPage(path: path, sourceID: router.context.lastTapSource)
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
