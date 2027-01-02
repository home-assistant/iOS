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

    func suggestedEntities() async throws -> IntentItemCollection<WidgetPictureElementsCardAppEntity> {
        let servers = try AppPanel.panelsPerServer().map { server, panels in
            (server: server, panels: panels.filter { $0.component == AppPanel.lovelaceComponent })
        }
        let cards = await Self.cards(of: servers.flatMap { server, panels in panels.map { (server, $0) } })
        var sections: [IntentItemSection<WidgetPictureElementsCardAppEntity>] = []
        var dashboard = 0
        for (server, panels) in servers {
            var entities: [WidgetPictureElementsCardAppEntity] = []
            for panel in panels {
                let cards = cards[dashboard]
                dashboard += 1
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
            if !entities.isEmpty {
                sections.append(.init(.init(stringLiteral: server.info.name), items: entities))
            }
        }
        return .init(sections: sections)
    }

    /// The cards of each dashboard, in the order of `dashboards`. Read together: a server that does
    /// not answer is then waited for once, not once for every dashboard.
    private static func cards(
        of dashboards: [(server: Server, panel: AppPanel)]
    ) async -> [[HADashboardPictureElementsCard]] {
        await withTaskGroup(of: (Int, [HADashboardPictureElementsCard]).self) { group in
            for (index, dashboard) in dashboards.enumerated() {
                group.addTask {
                    // A dashboard built by a strategy or never edited has no configuration to read.
                    let cards = try? await WidgetPictureElementsStore()
                        .cards(server: dashboard.server, dashboardPath: dashboard.panel.path)
                    return (index, cards ?? [])
                }
            }
            var cards = [[HADashboardPictureElementsCard]](repeating: [], count: dashboards.count)
            for await (index, found) in group {
                cards[index] = found
            }
            return cards
        }
    }
}
