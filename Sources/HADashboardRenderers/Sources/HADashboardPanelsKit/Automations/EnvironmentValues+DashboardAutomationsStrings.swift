import SwiftUI

private struct DashboardAutomationsStringsKey: EnvironmentKey {
    static let defaultValue = AutomationsStrings()
}

public extension EnvironmentValues {
    /// The words the automation, script and scene editors, the traces and the blueprints say.
    /// English unless the host sets its translations here.
    var dashboardAutomationsStrings: AutomationsStrings {
        get { self[DashboardAutomationsStringsKey.self] }
        set { self[DashboardAutomationsStringsKey.self] = newValue }
    }
}
