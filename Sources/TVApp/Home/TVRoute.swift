import Shared

/// A page of the TV app: a view of the built-in home, or of one of the user's own dashboards.
enum TVRoute: Hashable {
    case home(viewPath: String)
    /// `viewPath` is `nil` for the dashboard's first view.
    case dashboard(urlPath: String, viewPath: String?)

    /// Where a path a card navigates to leads.
    ///
    /// - Parameters:
    ///   - current: the page the card is on, which a path without a leading slash stays inside.
    ///   - dashboards: the addresses of the user's dashboards.
    /// - Returns: `nil` for a page the TV has nothing for.
    init?(path: String, from current: TVRoute, dashboards: Set<String>) {
        let address = path.split(whereSeparator: { $0 == "?" || $0 == "#" }).first.map(String.init) ?? path
        if !address.hasPrefix("/"), case let .dashboard(urlPath, _) = current {
            self = .dashboard(urlPath: urlPath, viewPath: address)
            return
        }
        if let viewPath = NativeHomePath.viewPath(forNavigationPath: address) {
            self = .home(viewPath: viewPath)
            return
        }
        guard let location = NativeHomePath.dashboardLocation(forRoute: address),
              dashboards.contains(location.urlPath) else {
            return nil
        }
        self = .dashboard(urlPath: location.urlPath, viewPath: location.viewPath)
    }
}
