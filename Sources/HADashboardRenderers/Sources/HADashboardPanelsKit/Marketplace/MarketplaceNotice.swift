import Foundation

/// What a Marketplace page tells in an alert with a title of its own (`showAlertDialog`).
struct MarketplaceNotice: Identifiable, Equatable {
    let id = UUID()
    let title: String
    var text: String?

    static func == (left: MarketplaceNotice, right: MarketplaceNotice) -> Bool {
        left.title == right.title && left.text == right.text
    }
}
