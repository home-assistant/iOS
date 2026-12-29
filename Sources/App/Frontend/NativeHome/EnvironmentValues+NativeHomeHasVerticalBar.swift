import SwiftUI

private struct NativeHomeHasVerticalBarKey: EnvironmentKey {
    static let defaultValue = false
}

extension EnvironmentValues {
    /// Whether the system lays the bars out in a column at the side, as on the iPhone Duo. The tab
    /// bar's screen follows it for its pages and what they present: read inside a tab, the system's
    /// own trait can say there is none.
    var nativeHomeHasVerticalBar: Bool {
        get { self[NativeHomeHasVerticalBarKey.self] }
        set { self[NativeHomeHasVerticalBarKey.self] = newValue }
    }
}
