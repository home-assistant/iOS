import Foundation

/// What looking for a card on the server came to.
enum WidgetPictureElementsCardLookup: Equatable {
    case found(WidgetPictureElementsLayout)
    /// The dashboard was read, and it no longer has the card.
    case gone
    /// Neither the server nor a copy from before has the card.
    case unavailable
}
