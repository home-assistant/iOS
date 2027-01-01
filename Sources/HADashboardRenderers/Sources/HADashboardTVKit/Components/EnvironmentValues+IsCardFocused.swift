#if os(tvOS)
import SwiftUI

extension EnvironmentValues {
    /// Whether the card a view is in has the remote's focus, and so a light background.
    @Entry var isCardFocused = false
}
#endif
