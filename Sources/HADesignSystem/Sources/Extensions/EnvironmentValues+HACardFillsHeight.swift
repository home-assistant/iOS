import SwiftUI

private struct HACardFillsHeightKey: EnvironmentKey {
    static let defaultValue = false
}

public extension EnvironmentValues {
    /// Whether an ``HACard`` grows to the height it is offered instead of hugging its content.
    ///
    /// A dashboard grid gives a card a number of rows, and the card's surface has to fill them:
    /// a tile with a slider under it is given two rows whatever its content measures.
    var haCardFillsHeight: Bool {
        get { self[HACardFillsHeightKey.self] }
        set { self[HACardFillsHeightKey.self] = newValue }
    }
}
