import SwiftUI

/// The `logbook` card: what a set of entities did over the last hours, newest first. One entity's
/// activity is a line of its states; several are listed with their names.
struct DashboardLogbookCardView: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.dashboardNow) private var fixedNow
    @State private var events: [HADashboardValue] = []
    /// The rows, worked out once for what was read rather than again each time a state moves, and
    /// nil until something was.
    @State private var days: [HALogbookListDay]?
    /// The entry whose details are open.
    @State private var openEntry: DashboardLogbookEntryTarget?

    let card: HADashboardLogbookCard

    /// How many entries a card shows: a day of a busy home is hundreds.
    private static let entryLimit = 50
    /// How often the card asks again while it is on screen.
    private static let refreshInterval: Duration = .seconds(60)

    var body: some View {
        let entities = card.followedEntities(in: context.hass)
        let nameDetail = card.shownNameDetail(in: context.hass)
        HALogbookCard(
            title: card.title,
            days: days ?? [],
            layout: nameDetail == .none ? .inline : .list,
            emptyMessage: days == nil ? nil : context.strings.logbookEmpty,
            linkLabel: context.strings.showMore,
            onOpenLink: {
                let path = LogbookAddress.path(
                    entities: entities,
                    now: fixedNow ?? Date(),
                    timeZone: context.presenter.timeZone
                )
                context.run(.navigate(path: path, replace: false))
            },
            onSelect: { entry in
                if let index = Int(entry.id), events.indices.contains(index) {
                    openEntry = DashboardLogbookEntryTarget(entry: events[index])
                }
            }
        )
        .sheet(item: $openEntry) { target in
            DashboardLogbookEntryDetails(entry: target.entry, now: fixedNow ?? Date())
        }
        .task(id: entities) {
            while !Task.isCancelled {
                let loaded = await context.loadLogbook(entities, card.hoursToShow)
                events = Array(loaded.filter(card.shows).prefix(Self.entryLimit))
                days = context.logbookDays(of: events, now: fixedNow ?? Date(), nameDetail: nameDetail)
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
