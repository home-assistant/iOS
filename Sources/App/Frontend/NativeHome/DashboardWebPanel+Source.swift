import Shared

extension DashboardWebPanel {
    /// What a web frame loads for the panel.
    var source: NativeHomeWebSource {
        switch self {
        case let .webpage(url): .address(url)
        case let .addon(slug): .addon(slug: slug)
        }
    }
}
