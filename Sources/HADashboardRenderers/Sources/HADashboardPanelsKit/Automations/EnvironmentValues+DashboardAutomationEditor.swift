import SwiftUI

private struct DashboardAutomationEditorKey: EnvironmentKey {
    static let defaultValue: DashboardAutomationEditorAction? = nil
}

public extension EnvironmentValues {
    /// Opens the editor of an automation, a script or a scene, which the host sets. Without it the
    /// pages push the editor. A host leaves it out inside an editor it already shows, so that what
    /// is opened from there does not replace the one being edited.
    var dashboardAutomationEditor: DashboardAutomationEditorAction? {
        get { self[DashboardAutomationEditorKey.self] }
        set { self[DashboardAutomationEditorKey.self] = newValue }
    }
}
