#if !os(watchOS)
import HAIconic
import SwiftUI

/// One button of a media player's card.
public struct HAMediaControl: Identifiable {
    public let id: String
    let icon: MaterialDesignIcons
    let label: String
    let isTransport: Bool
    let badge: String?
    let action: () -> Void

    /// - Parameters:
    ///   - id: tells the buttons of a card apart.
    ///   - label: what the button does, for assistive technologies: it has no words on screen.
    ///   - isTransport: draws the button larger, as the frontend does for play, pause and stop.
    ///   - badge: a count on the button's corner, such as how many players are grouped.
    public init(
        id: String,
        icon: MaterialDesignIcons,
        label: String,
        isTransport: Bool = false,
        badge: String? = nil,
        action: @escaping () -> Void
    ) {
        self.id = id
        self.icon = icon
        self.label = label
        self.isTransport = isTransport
        self.badge = badge
        self.action = action
    }
}
#endif
