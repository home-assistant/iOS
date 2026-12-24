import TVServices

/// Shows the areas of the home when the app is at the top of the Home Screen, as the app last wrote them.
final class TopShelfProvider: TVTopShelfContentProvider {
    override func loadTopShelfContent(completionHandler: @escaping ((any TVTopShelfContent)?) -> Void) {
        guard let folder = TVTopShelfFolder.shared, let contents = folder.read() else {
            // The app's own image, until it is signed in.
            completionHandler(nil)
            return
        }
        let section = TVTopShelfItemCollection(items: contents.items.map { Self.item(for: $0, in: folder) })
        section.title = contents.title
        completionHandler(TVTopShelfSectionedContent(sections: [section]))
    }

    private static func item(
        for item: TVTopShelfContents.Item,
        in folder: TVTopShelfFolder
    ) -> TVTopShelfSectionedItem {
        let result = TVTopShelfSectionedItem(identifier: item.id)
        result.title = item.title
        result.imageShape = .square
        let image = folder.imageURL(item.image)
        result.setImageURL(image, for: .screenScale1x)
        result.setImageURL(image, for: .screenScale2x)
        result.displayAction = TVTopShelfAction(url: item.url)
        return result
    }
}
