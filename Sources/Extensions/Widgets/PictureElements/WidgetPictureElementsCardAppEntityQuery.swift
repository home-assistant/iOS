import AppIntents
import Foundation
import Shared

@available(iOS 17.0, macOS 14.0, watchOS 10.0, *)
struct WidgetPictureElementsCardAppEntityQuery: EntityQuery {
    func entities(for identifiers: [String]) async throws -> [WidgetPictureElementsCardAppEntity] {
        // Answered without the server, so that a widget away from home keeps its configuration.
        let panels = try AppPanel.panelsPerServer()
        return identifiers.compactMap { id in
            guard let card = WidgetPictureElementsCardReference(id: id) else { return nil }
            let title = panels.first { $0.key.identifier.rawValue == card.serverId }?.value
                .first { $0.path == card.dashboardPath }?.title ?? card.dashboardPath
            return .init(id: id, title: card.title ?? title, dashboardTitle: title)
        }
    }

    func suggestedEntities() async throws -> [WidgetPictureElementsCardAppEntity] {
        var entities: [WidgetPictureElementsCardAppEntity] = []
        for (server, panels) in try AppPanel.panelsPerServer() {
            for panel in panels where panel.component == AppPanel.lovelaceComponent {
                // A dashboard built by a strategy or never edited has no configuration to read.
                let cards = await (
                    try? WidgetPictureElementsStore()
                        .cards(server: server, dashboardPath: panel.path)
                ) ?? []
                let references = WidgetPictureElementsCardReference.references(
                    serverId: server.identifier.rawValue,
                    dashboardPath: panel.path,
                    cards: cards
                )
                entities += references.enumerated().compactMap { index, card in
                    // A card without a still picture, such as a camera, has nothing for a widget to show.
                    guard WidgetPictureElementsLayout(card: cards[index]) != nil else { return nil }
                    return .init(
                        id: card.id,
                        // A card without a title is told from the others by its place.
                        title: card.title ?? (index == 0 ? panel.title : "\(panel.title) (\(index + 1))"),
                        dashboardTitle: panel.title
                    )
                }
            }
        }
        return entities
    }
}
