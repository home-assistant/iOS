#if !os(watchOS)
import HAIconic
import SwiftUI

/// One of the buttons under a cover's drawing: open, stop or close, with the word under its icon.
public struct HAMoreInfoCoverButton: Identifiable {
    public let id: String
    let icon: MaterialDesignIcons
    let title: String
    let label: String
    let isDisabled: Bool
    let action: () -> Void

    /// - Parameters:
    ///   - title: The word under the icon: "Open".
    ///   - label: What the button does, for assistive technologies: "Open cover".
    public init(
        id: String,
        icon: MaterialDesignIcons,
        title: String,
        label: String,
        isDisabled: Bool = false,
        action: @escaping () -> Void
    ) {
        self.id = id
        self.icon = icon
        self.title = title
        self.label = label
        self.isDisabled = isDisabled
        self.action = action
    }
}
#endif
