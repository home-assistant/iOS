import AppIntents
import Foundation

@available(iOS 17.0, macOS 14.0, watchOS 10.0, *)
struct WidgetPictureElementsCardAppEntity: AppEntity {
    static let typeDisplayRepresentation = TypeDisplayRepresentation(name: .init(
        "widgets.picture_elements.parameter.card",
        defaultValue: "Card"
    ))
    static let defaultQuery = WidgetPictureElementsCardAppEntityQuery()

    var id: String
    var title: String
    var dashboardTitle: String

    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(title: "\(title)", subtitle: "\(dashboardTitle)")
    }
}
