import HADashboardPanelsKit
import Shared

extension DashboardSystemPagesStrings {
    /// The words of the system's pages, the developer tools and the discovery browsers in the
    /// user's language, from the app's translations. Held by reference, they are read once.
    static let app: DashboardSystemPagesStrings = {
        let strings = DashboardSystemPagesStrings()
        strings.backup = .app
        strings.core = .app
        strings.machine = .app
        strings.tools = .app
        return strings
    }()
}
