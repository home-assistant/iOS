#if os(tvOS)
import SwiftUI

public extension EnvironmentValues {
    /// Called when a tile is held to open its entity's details: whoever shows the dashboard knows from
    /// then on that the user found it.
    @Entry var tvTileWasHeld: () -> Void = {}
}
#endif
