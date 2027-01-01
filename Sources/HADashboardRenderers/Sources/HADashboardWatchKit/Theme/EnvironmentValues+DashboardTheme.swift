#if os(watchOS)
import SwiftUI

extension EnvironmentValues {
    /// The theme a dashboard, or a part of it that names its own, is drawn in.
    @Entry var dashboardTheme: ResolvedTheme = .dark
}
#endif
