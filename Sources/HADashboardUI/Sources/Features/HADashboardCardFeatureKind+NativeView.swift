import Foundation

extension HADashboardCardFeatureKind {
    /// Whether the renderer draws this kind of feature. The parser reads every feature the
    /// frontend has; the ones with no native view yet are left out of their card.
    var hasNativeView: Bool {
        switch self {
        case .lightBrightness, .coverOpenClose, .targetTemperature, .fanSpeed, .alarmModes, .lockCommands, .toggle,
             .trendGraph:
            true
        default:
            false
        }
    }
}
