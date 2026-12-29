import Foundation

/// What the Top Shelf shows. The app writes it where its extension reads it: the extension has a moment
/// to answer, and neither the session nor the network to ask Home Assistant with.
struct TVTopShelfContents: Codable, Equatable {
    struct Item: Codable, Equatable {
        let id: String
        let title: String
        /// The name of the item's image, next to the contents.
        let image: String
        /// What selecting the item opens in the app.
        let url: URL
    }

    /// What the items are.
    let title: String
    let items: [Item]
}
