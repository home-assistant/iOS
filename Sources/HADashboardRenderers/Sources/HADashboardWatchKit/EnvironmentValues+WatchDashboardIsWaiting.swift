#if os(watchOS)
import SwiftUI

public extension EnvironmentValues {
    /// Whether what a dashboard draws is not current: saved from the last launch, with the server still to
    /// answer.
    ///
    /// While it is, the dashboard is drawn without colour. Its header and footer are the host's, and keep
    /// theirs. Nothing is put above the content to say so, which would move it when it went.
    @Entry var watchDashboardIsWaiting = false
}
#endif
