#if os(tvOS)
import SwiftUI

public extension FocusedValues {
    /// Whether focus is on a tile that acts as soon as it is selected, so that its entity's details are
    /// only reached by holding it. `nil` when focus is on anything else.
    ///
    /// Nothing about a tile says it can be held: whoever shows the dashboard can, while this is true.
    @Entry var tvTileActsWhenSelected: Bool?
}
#endif
