import SwiftUI

private struct SystemPagesDrawsMapsKey: EnvironmentKey {
    static let defaultValue = true
}

extension EnvironmentValues {
    /// Whether a page draws the maps it has. Their tiles come from Apple's servers after the page
    /// is drawn, so the snapshot tests draw the pages without them.
    var systemPagesDrawsMaps: Bool {
        get { self[SystemPagesDrawsMapsKey.self] }
        set { self[SystemPagesDrawsMapsKey.self] = newValue }
    }
}
