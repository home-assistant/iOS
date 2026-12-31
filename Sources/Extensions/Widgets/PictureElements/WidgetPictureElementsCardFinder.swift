import Foundation
import Shared

/// Finds the `picture-elements` cards of a dashboard, wherever they are nested: in a view, a
/// section, a stack, or a custom card that wraps another card.
enum WidgetPictureElementsCardFinder {
    static let cardType = "picture-elements"

    static func cards(in dashboard: HADashboardValue) -> [HADashboardPictureElementsCard] {
        if let items = dashboard.arrayValue {
            return items.flatMap(cards(in:))
        }
        guard let object = dashboard.objectValue else { return [] }
        if object["type"]?.stringValue == cardType {
            return [HADashboardPictureElementsCard(value: dashboard)]
        }
        // Sorted, so that a card keeps its index from one read to the next.
        return object.sorted { $0.key < $1.key }.flatMap { cards(in: $0.value) }
    }
}
