import Shared

extension DashboardUnavailableFeature {
    /// What the feature is called in the sentence that says it is not available.
    var name: String {
        switch self {
        case .historyPage: L10n.NativeHome.Unavailable.historyPage
        case .activityPage: L10n.NativeHome.Unavailable.activityPage
        case .lockCode: L10n.NativeHome.Unavailable.lockCode
        case .mediaBrowser: L10n.NativeHome.Unavailable.mediaBrowser
        case .mediaJoin: L10n.NativeHome.Unavailable.mediaJoin
        case .favoritesEdit: L10n.NativeHome.Unavailable.favoritesEdit
        case .favoritesReset: L10n.NativeHome.Unavailable.favoritesReset
        case .favoritesCopy: L10n.NativeHome.Unavailable.favoritesCopy
        case .voiceAssistants: L10n.NativeHome.Unavailable.voiceAssistants
        case .labels: L10n.NativeHome.Unavailable.labels
        case .activityEntry: L10n.NativeHome.Unavailable.activityEntry
        case .vacuumAreaMapping: L10n.NativeHome.Unavailable.vacuumAreaMapping
        case .scriptFields: L10n.NativeHome.Unavailable.scriptFields
        }
    }
}
