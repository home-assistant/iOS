import Shared

extension DashboardUnavailableFeature {
    /// What the feature is called in the sentence that says it is not available.
    var name: String {
        switch self {
        case .lockCode: L10n.NativeHome.Unavailable.lockCode
        case .mediaBrowser: L10n.NativeHome.Unavailable.mediaBrowser
        case .mediaJoin: L10n.NativeHome.Unavailable.mediaJoin
        case .voiceAssistants: L10n.NativeHome.Unavailable.voiceAssistants
        case .labels: FrontendStrings.uiComponentsLabelPickerLabels
        case .vacuumAreaMapping: L10n.NativeHome.Unavailable.vacuumAreaMapping
        case .scriptFields: L10n.NativeHome.Unavailable.scriptFields
        case .createZone: L10n.NativeHome.Unavailable.createZone
        }
    }
}
