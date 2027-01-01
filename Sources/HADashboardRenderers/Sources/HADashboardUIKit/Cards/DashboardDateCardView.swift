import SwiftUI

/// The `date` card: today's date, written as the card asks, in its own zone or the home's. The
/// app's side of the frontend's `hui-date-card`; it turns to the next day at midnight.
struct DashboardDateCardView: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.dashboardNow) private var fixedNow
    let card: HADashboardDateCard

    var body: some View {
        TimelineView(.everyMinute) { timeline in
            HADateCard(
                title: card.title,
                text: DateCardText.text(
                    of: fixedNow ?? timeline.date,
                    format: card.dateFormat,
                    locale: context.presenter.language,
                    timeZone: card.timeZone.flatMap(TimeZone.init(identifier:)) ?? context.presenter.timeZone
                ),
                size: Self.size(card.dateSize),
                hasBackground: card.hasNoBackground != true
            )
        }
    }

    /// The size the card names, small when it names none or one not known.
    static func size(_ size: HADashboardDateCardDateSize?) -> HADateCardSize {
        switch size {
        case .medium: .medium
        case .large: .large
        case .small, .unknown, nil: .small
        }
    }
}

#Preview {
    VStack {
        DashboardCardView(card: DashboardPreviewFixtures.card(yaml: "type: date"))
        DashboardCardView(card: DashboardPreviewFixtures.card(yaml: "type: date\ntitle: Today\ndate_size: large"))
    }
    .padding()
    .environmentObject(DashboardPreviewFixtures.context)
}
