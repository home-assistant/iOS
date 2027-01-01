import SwiftUI

/// The `clock` card: the time, in digits or on a face.
///
/// A card with no time zone of its own shows the device's rather than the server's.
struct DashboardClockCardView: View {
    let card: HADashboardClockCard

    var body: some View {
        let timeZone = card.timeZone.flatMap(TimeZone.init(identifier:)) ?? .current
        TimelineView(.periodic(from: .now, by: card.showsSeconds ? 1 : 15)) { timeline in
            if card.isAnalog {
                HAAnalogClockCard(
                    date: timeline.date,
                    title: card.title,
                    diameter: {
                        switch card.size {
                        case .small, .unknown: 120
                        case .medium: 160
                        case .large: 200
                        }
                    }(),
                    showsSeconds: card.showsSeconds,
                    showsBackground: card.hasBackground
                )
                // The face draws the hands for the time zone it is in.
                .environment(\.timeZone, timeZone)
            } else {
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
                    timeZone: timeZone,
                    showsBackground: card.hasBackground
                )
            }
        }
    }
}

#Preview {
    VStack {
        DashboardCardView(card: DashboardPreviewFixtures.card(yaml: "type: clock"))
        DashboardCardView(card: DashboardPreviewFixtures.card(yaml: "type: clock\nclock_style: analog"))
        DashboardCardView(card: DashboardPreviewFixtures.card(
            yaml: "type: clock\ntitle: Tokyo\nclock_size: large\nshow_seconds: true\ntime_zone: Asia/Tokyo"
        ))
    }
    .padding()
    .environmentObject(DashboardPreviewFixtures.context)
}
