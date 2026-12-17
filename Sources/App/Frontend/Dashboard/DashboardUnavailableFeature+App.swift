import Shared

extension DashboardUnavailableFeature {
    /// What the feature is called in the sentence that says it is not available.
    var name: String {
        switch self {
        case .addTo: L10n.NativeHome.Unavailable.addTo
        case .historyPage: L10n.NativeHome.Unavailable.historyPage
        case .activityPage: L10n.NativeHome.Unavailable.activityPage
        case .lockCode: L10n.NativeHome.Unavailable.lockCode
        case .mediaBrowser: L10n.NativeHome.Unavailable.mediaBrowser
        case .mediaJoin: L10n.NativeHome.Unavailable.mediaJoin
        }
    }
}
