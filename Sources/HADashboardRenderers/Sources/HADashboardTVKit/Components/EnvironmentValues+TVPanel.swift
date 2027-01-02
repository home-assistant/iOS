#if os(tvOS)
import SwiftUI

extension EnvironmentValues {
    /// Whether the card is all there is on its page, and has the whole screen to itself.
    @Entry var tvIsPanel = false
}
#endif
