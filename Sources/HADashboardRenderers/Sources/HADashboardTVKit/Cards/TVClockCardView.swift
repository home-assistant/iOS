#if os(tvOS)
import SwiftUI

/// The time, on the user's clock.
struct TVClockCardView: View {
    @EnvironmentObject private var context: DashboardContext

    var body: some View {
        TVPanel {
            TimelineView(.everyMinute) { timeline in
                VStack(alignment: .leading) {
                    TVCardText(text: context.presenter.timeText(timeline.date))
                        .font(.system(size: 64, weight: .semibold).monospacedDigit())
                    TVCardText(text: context.presenter.dateText(timeline.date), isSecondary: true)
                        .font(.system(size: 27))
                }
            }
        }
    }
}

#Preview {
    TVClockCardView()
        .padding(80)
        .environmentObject(TVDashboardPreviewFixtures.context)
}
#endif
