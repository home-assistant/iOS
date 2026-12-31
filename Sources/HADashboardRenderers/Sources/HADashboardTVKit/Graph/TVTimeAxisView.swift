#if os(tvOS)
import Charts
import SwiftUI

/// The times of a graph that has only timelines, whose plots would otherwise have written them.
struct TVTimeAxisView: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.dashboardTheme) private var theme

    let interval: DateInterval
    let tickCount: Int

    var body: some View {
        Chart {
            RuleMark(x: .value("Time", interval.start))
                .foregroundStyle(.clear)
        }
        .chartXScale(domain: interval.start ... interval.end)
        .chartYAxis(.hidden)
        .chartXAxis {
            AxisMarks(values: .automatic(desiredCount: tickCount)) { mark in
                AxisValueLabel {
                    if let date = mark.as(Date.self) {
                        Text(context.presenter.axisText(date, spanning: interval.duration))
                            .font(.system(size: 22))
                            .foregroundStyle(theme.color(.secondaryText))
                    }
                }
            }
        }
        .environment(\.timeZone, context.presenter.timeZone)
        .frame(height: 34)
        .accessibilityHidden(true)
    }
}
#endif
