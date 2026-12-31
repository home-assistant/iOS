#if os(tvOS)
import SwiftUI

/// The `calendar` card. By month, the remote goes from day to day and the events of the day it is on are
/// beside it; as a list, the card is the events of the next days. Events are only read here: writing one
/// takes more typing than a remote is good for.
struct TVCalendarCardView: View {
    @EnvironmentObject private var context: DashboardContext

    let card: HADashboardCalendarCard

    var body: some View {
        var calendar = Calendar.current
        calendar.timeZone = context.presenter.timeZone
        calendar.locale = context.presenter.language
        return Group {
            if card.isList {
                TVCalendarListView(card: card, calendar: calendar)
            } else {
                TVCalendarMonthView(card: card, calendar: calendar)
            }
        }
    }
}

extension HADashboardCalendarCard {
    var isList: Bool {
        initialView == .listWeek
    }

    /// The place of a calendar among the card's, which its colour is by.
    func colorIndex(of entityId: String) -> Int {
        entities.firstIndex(of: entityId) ?? 0
    }
}

#Preview {
    TVCalendarCardView(card: HADashboardCalendarCard(value: ["entities": ["calendar.family"]]))
        .padding(80)
        .environmentObject(TVDashboardPreviewFixtures.context)
}
#endif
