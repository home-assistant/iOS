import Foundation

/// How the native editors of automations, scripts and scenes are drawn. Both edit the same way;
/// the host lets the user choose.
public enum DashboardAutomationEditorStyle: String, CaseIterable, Sendable {
    /// The system's forms, lists and controls.
    case platform
    /// The cards and fields of Home Assistant's frontend.
    case homeAssistant
}
