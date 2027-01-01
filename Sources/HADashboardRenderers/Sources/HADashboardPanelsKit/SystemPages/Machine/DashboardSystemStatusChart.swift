import Charts
import HADashboardUIKit
import SwiftUI

/// How busy the processor or the memory was over the last five minutes (`_chartOptions` of
/// `ha-config-hardware-overview`): the share in percent against the time of each reading.
struct DashboardSystemStatusChart: View {
    /// The time between two readings, which places those the server sent without a time.
    private static let interval: TimeInterval = 5

    @Environment(\.dashboardPanelNow) private var now
    let samples: [SystemStatus]
    /// The share charted, from 0 to 100.
    let share: KeyPath<SystemStatus, Double>
    let presenter: DashboardEntityPresenter

    /// When the newest reading was made, where the chart ends.
    private var end: Date {
        samples.last?.date ?? now ?? Date()
    }

    private var start: Date {
        end.addingTimeInterval(-Self.interval * Double(SystemStatusHistory.capacity - 1))
    }

    private func date(at index: Int) -> Date {
        samples[index].date ?? end.addingTimeInterval(-Self.interval * Double(samples.count - 1 - index))
    }

    var body: some View {
        Chart(samples.indices, id: \.self) { index in
            AreaMark(x: .value("", date(at: index)), y: .value("", samples[index][keyPath: share]))
                .foregroundStyle(Color.haPrimary.opacity(0.17))
            LineMark(x: .value("", date(at: index)), y: .value("", samples[index][keyPath: share]))
                .foregroundStyle(Color.haPrimary)
        }
        .chartXScale(domain: start ... end)
        .chartYScale(domain: 0 ... 100)
        .chartXAxis {
            AxisMarks(values: .stride(by: .minute, count: 2)) { mark in
                AxisGridLine()
                AxisValueLabel {
                    if let date = mark.as(Date.self) {
                        Text(presenter.timeText(date))
                    }
                }
            }
        }
        .chartYAxis {
            AxisMarks(position: .leading, values: [0, 20, 40, 60, 80, 100]) { mark in
                AxisGridLine()
                AxisValueLabel {
                    if let percent = mark.as(Int.self) {
                        Text(verbatim: "\(percent)%")
                    }
                }
            }
        }
        .frame(height: 160)
    }
}

#Preview {
    DashboardSystemStatusChart(
        samples: [12, 30, 22, 64, 41].map {
            SystemStatus(cpuPercent: $0, memoryUsedPercent: 40, memoryUsedMB: 1600, memoryFreeMB: 2400)
        },
        share: \.cpuPercent,
        presenter: DashboardPreviewFixtures.context.presenter
    )
    .padding()
}
