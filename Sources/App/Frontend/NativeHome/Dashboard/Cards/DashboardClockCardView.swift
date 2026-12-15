import Shared
import SwiftUI

/// The `clock` card: the time, in digits.
///
/// A card that asks for an analog face is drawn in digits too, and a card with no time zone of
/// its own shows the device's rather than the server's.
struct DashboardClockCardView: View {
    let card: LovelaceClockCard

    var body: some View {
        TimelineView(.periodic(from: .now, by: card.showsSeconds ? 1 : 15)) { timeline in
            HAClockCard(
                date: timeline.date,
                title: card.title,
                size: {
                    switch card.size {
                    case .small, .unknown: .small
                    case .medium: .medium
                    case .large: .large
                    }
                }(),
                showsSeconds: card.showsSeconds,
                showsDate: card.showsDate,
                timeZone: card.timeZone.flatMap(TimeZone.init(identifier:)) ?? .current,
                showsBackground: card.hasBackground
            )
        }
    }
}

#Preview {
    VStack {
        DashboardCardView(card: DashboardPreviewFixtures.card(yaml: "type: clock"))
        DashboardCardView(card: DashboardPreviewFixtures.card(
            yaml: "type: clock\ntitle: Tokyo\nclock_size: large\nshow_seconds: true\ntime_zone: Asia/Tokyo"
        ))
    }
    .padding()
    .environmentObject(DashboardPreviewFixtures.context)
}
