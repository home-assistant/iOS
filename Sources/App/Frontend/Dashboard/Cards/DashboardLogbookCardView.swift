import Shared
import SwiftUI

/// The `logbook` card: what a set of entities did over the last hours, newest first.
struct DashboardLogbookCardView: View {
    @EnvironmentObject private var context: DashboardContext
    @State private var events: [HADashboardValue]?

    let card: HADashboardLogbookCard

    /// How many entries a card shows: a day of a busy home is hundreds.
    private static let entryLimit = 20
    /// How often the card asks again while it is on screen.
    private static let refreshInterval: Duration = .seconds(60)

    var body: some View {
        let presenter = context.presenter
        HALogbookCard(
            title: card.title,
            entries: (events ?? []).prefix(Self.entryLimit).enumerated().compactMap { index, event in
                guard let entityId = event["entity_id"]?.stringValue, let when = event["when"]?.doubleValue else {
                    return nil
                }
                let state = context.states.entity(entityId)
                let domain = DashboardEntityState.domain(of: entityId)
                return HALogbookEntry(
                    id: "\(index):\(entityId):\(when)",
                    when: Date(timeIntervalSince1970: when),
                    name: state.map { presenter.name(entityId: entityId, entity: $0) }
                        ?? event["name"]?.stringValue ?? entityId,
                    message: event["message"]?.stringValue
                        ?? event["state"]?.stringValue
                        .map { Domain.localizedState(for: $0, domain: domain).leadingCapitalized } ?? "",
                    icon: presenter.icon(entityId: entityId, entity: state)
                )
            },
            emptyMessage: events == nil ? nil : L10n.NativeHome.Logbook.empty,
            onSelect: { entry in
                if let entityId = entry.id.split(separator: ":").dropFirst().first {
                    context.run(.moreInfo(entityId: String(entityId)))
                }
            }
        )
        .task(id: card.entities) {
            while !Task.isCancelled {
                events = await context.loadLogbook(card.entities, card.hoursToShow)
                try? await Task.sleep(for: Self.refreshInterval)
            }
        }
    }
}

#Preview {
    DashboardCardView(card: DashboardPreviewFixtures.card(
        yaml: "type: logbook\ntarget:\n  entity_id:\n    - lock.front_door"
    ))
    .padding()
    .environmentObject(DashboardPreviewFixtures.context)
}
