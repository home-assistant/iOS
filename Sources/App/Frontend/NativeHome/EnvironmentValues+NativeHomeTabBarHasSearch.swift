import SwiftUI

private struct NativeHomeTabBarHasSearchKey: EnvironmentKey {
    static let defaultValue = false
}

extension EnvironmentValues {
    /// Whether the page is shown over a tab bar that already has the search tab. The tab bar says
    /// so for the pages in its tabs; a page shown without it (over the whole screen, in a window
    /// of its own) is not told, and offers the search in its own bar.
    var nativeHomeTabBarHasSearch: Bool {
        get { self[NativeHomeTabBarHasSearchKey.self] }
        set { self[NativeHomeTabBarHasSearchKey.self] = newValue }
    }
}
