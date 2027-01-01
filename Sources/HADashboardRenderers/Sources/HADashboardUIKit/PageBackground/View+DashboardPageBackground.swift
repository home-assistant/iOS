import SwiftUI

public extension View {
    /// Puts behind a page of a dashboard what the frontend has behind it: the view's own
    /// background or the dashboard's, else the theme's, else the plain page.
    ///
    /// - Parameter background: the view's, or the dashboard's for a view that has none.
    func dashboardPageBackground(_ background: HADashboardBackground? = nil, context: DashboardContext) -> some View {
        modifier(DashboardPageBackgroundModifier(background: background, context: context))
    }
}
