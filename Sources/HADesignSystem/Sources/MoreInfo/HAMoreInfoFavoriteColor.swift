#if !os(watchOS)
import SwiftUI

/// One of the colours a light's more-info dialog offers as a shortcut.
public struct HAMoreInfoFavoriteColor: Identifiable {
    public let id: String
    let color: Color
    let isPale: Bool
    let label: String
    let action: () -> Void

    /// - Parameters:
    ///   - isPale: The colour is too close to the dialog's own to show without an outline: the
    ///     frontend outlines a colour whose luminance is over 0.8.
    ///   - label: What the colour is, for assistive technologies.
    public init(id: String, color: Color, isPale: Bool, label: String, action: @escaping () -> Void) {
        self.id = id
        self.color = color
        self.isPale = isPale
        self.label = label
        self.action = action
    }
}
#endif
