#if !os(macOS)
import HADashboardUIKit
import Shared

extension MacSidebarItem {
    /// The page as the native home's search finds it, for a page of the server's. `nil` for the
    /// profile and the notifications, which are not pages.
    var searchItem: DashboardSearchItem? {
        guard case let .panel(path) = kind else {
            return nil
        }
        let materialIcon: MaterialDesignIcons? = if case let .material(icon) = icon { icon } else { nil }
        return DashboardSearchItem(kind: .page, target: .page(path), title: title, keywords: [path], icon: materialIcon)
    }
}
#endif
