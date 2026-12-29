import Foundation
import HADashboardPanelsKit
import Shared

/// How the native editor of an automation, a script or a scene looks. One of the alternatives the
/// Native Home experiment is trying, chosen in its configuration.
enum NativeHomeAutomationEditorStyle: String, CaseIterable, Identifiable {
    /// The system's forms and controls, as Apple's own apps have them.
    case platform
    /// The cards and fields of Home Assistant's frontend.
    case homeAssistant

    var id: String { rawValue }

    var title: String {
        switch self {
        case .platform: return L10n.NativeHome.Configuration.AutomationEditor.platform
        case .homeAssistant: return L10n.NativeHome.Configuration.AutomationEditor.homeAssistant
        }
    }

    /// What the editors are told to look like.
    var dashboardStyle: DashboardAutomationEditorStyle {
        switch self {
        case .platform: return .platform
        case .homeAssistant: return .homeAssistant
        }
    }
}
