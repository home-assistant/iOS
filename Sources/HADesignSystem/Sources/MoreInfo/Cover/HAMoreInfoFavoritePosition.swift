#if !os(watchOS)
import SwiftUI

/// One of the positions a cover's or a valve's more-info dialog offers as a shortcut.
public struct HAMoreInfoFavoritePosition: Identifiable {
    public let id: String
    let title: String
    let label: String
    let isActive: Bool
    let action: () -> Void

    /// - Parameters:
    ///   - title: The position as the button says it: "25%".
    ///   - label: What the button does, for assistive technologies: "Set position to 25%".
    ///   - isActive: The cover is at this position right now.
    public init(id: String, title: String, label: String, isActive: Bool = false, action: @escaping () -> Void) {
        self.id = id
        self.title = title
        self.label = label
        self.isActive = isActive
        self.action = action
    }
}
#endif
