import SwiftUI

private struct DashboardAutomationEditorStyleKey: EnvironmentKey {
    static let defaultValue = DashboardAutomationEditorStyle.homeAssistant
}

public extension EnvironmentValues {
    /// How the automation, script and scene editors are drawn. A host sets it on its pages and in
    /// what it puts around the ones they push or present.
    var dashboardAutomationEditorStyle: DashboardAutomationEditorStyle {
        get { self[DashboardAutomationEditorStyleKey.self] }
        set { self[DashboardAutomationEditorStyleKey.self] = newValue }
    }
}
