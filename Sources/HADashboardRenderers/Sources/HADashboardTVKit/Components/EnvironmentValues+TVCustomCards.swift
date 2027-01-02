#if os(tvOS)
import SwiftUI

public extension EnvironmentValues {
    /// Whether a custom card, which a television cannot draw, says so in its place. Left out otherwise.
    @Entry var tvShowsCustomCards = false
}
#endif
