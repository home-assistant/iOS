import SwiftUI

private struct DashboardVoiceStringsKey: EnvironmentKey {
    static let defaultValue = DashboardVoiceStrings()
}

public extension EnvironmentValues {
    /// The words the voice assistants' and Cloud's pages say. English unless the host sets its
    /// translations here.
    var dashboardVoiceStrings: DashboardVoiceStrings {
        get { self[DashboardVoiceStringsKey.self] }
        set { self[DashboardVoiceStringsKey.self] = newValue }
    }
}
