import HADashboardUIKit
import SwiftUI

/// Deleting a statistic's values in a time range (`dialog-statistics-clear-range`), in a sheet's
/// stack: what it is for and that it cannot be undone, the start and the end of the range, what
/// the statistic holds over it (which is what would be deleted), and Cancel and Delete at the
/// bottom. Delete is only offered for a range that ends after it starts and holds something.
struct DashboardStatisticsClearRangeView<Host: DashboardSystemPagesHost>: View {
    @Environment(\.dashboardSystemPagesStrings) private var pagesStrings
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @Environment(\.dashboardPanelNow) private var now
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var host: Host
    @State private var start: Date?
    @State private var end: Date?
    /// What the statistic holds over the range; `nil` while it is read.
    @State private var preview: Preview?
    @State private var failure: String?
    @State private var isBusy = false
    private let statistic: ToolsStatistic
    private let name: String

    /// What was read of a range.
    private struct Preview {
        var period: ToolsStatisticsPeriod
        var start: Date
        var values: [ToolsStatisticValue]
    }

    /// What a read is of, which starts another when it changes.
    private struct Range: Hashable {
        var start: Date?
        var end: Date?
    }

    init(host: Host, statistic: ToolsStatistic, name: String) {
        self.host = host
        self.statistic = statistic
        self.name = name
    }

    private var strings: SystemPagesToolsStrings {
        pagesStrings.tools
    }

    private var isValid: Bool {
        guard let start, let end else {
            return false
        }
        return StatisticsClearRange.isValid(start: start, end: end)
    }

    private var hasData: Bool {
        preview?.values.isEmpty == false
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
                Text(strings.statisticsClearRangeInfo(name))
                HADateTimeInput(value: $start, label: strings.statisticsRangeStart, isDisabled: isBusy)
                HADateTimeInput(value: $end, label: strings.statisticsRangeEnd, isDisabled: isBusy)
                if let failure {
                    HAAlertView(failure, alertType: .error)
                }
                if !isValid {
                    HAAlertView(strings.statisticsClearRangeInvalid, alertType: .error)
                } else if let preview {
                    if preview.values.isEmpty {
                        Text(strings.statisticsClearRangeNone)
                            .haTextStyle(.secondary)
                            .frame(maxWidth: .infinity, minHeight: 120)
                    } else {
                        chart(preview)
                    }
                } else {
                    ProgressView()
                        .frame(maxWidth: .infinity, minHeight: 120)
                }
            }
            .padding(DesignSystem.Spaces.two)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .dashboardBottomButtons {
            HStack(spacing: DesignSystem.Spaces.two) {
                Button {
                    dismiss()
                } label: {
                    Text(panelStrings.cancelLabel)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.secondaryButton)
                .disabled(isBusy)
                Button {
                    Task {
                        await delete()
                    }
                } label: {
                    HStack {
                        if isBusy {
                            ProgressView()
                        }
                        Text(strings.delete)
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.negativeButton)
                .disabled(isBusy || !isValid || !hasData)
            }
        }
        .navigationTitle(strings.statisticsClearRangeTitle)
        .navigationBarTitleDisplayMode(.inline)
        .interactiveDismissDisabled(isBusy)
        .task {
            if start == nil, end == nil {
                let range = StatisticsClearRange.initialRange(now: now ?? Date())
                start = range.start
                end = range.end
            }
        }
        .task(id: Range(start: start, end: end)) {
            await read()
        }
    }

    /// What would be deleted, drawn as the frontend draws it: a bar a period, of how much the
    /// statistic changed over it, or of its mean when it has one.
    private func chart(_ preview: Preview) -> some View {
        HAStatisticsChart(
            bars: preview.values.map { value in
                HAStatisticsBar(
                    date: value.startDate,
                    contributions: [.init(name: name, value: value.change ?? value.mean ?? 0)]
                )
            },
            height: 240,
            unit: preview.period == .hour ? .hour : .minute,
            domain: end.map { preview.start ... max($0, preview.start) },
            valueUnit: statistic.unit,
            showsLegend: false
        )
    }

    /// Reads what the statistic holds over the range: by five minutes for a short range, by the
    /// hour for a long one, and by the hour again when the short-term statistics are already
    /// purged.
    private func read() async {
        preview = nil
        failure = nil
        guard let start, let end, isValid else {
            return
        }
        var period = StatisticsClearRange.previewPeriod(start: start, end: end)
        var result = await values(start: start, end: end, period: period)
        if period == .fiveMinutes, case let .success(found) = result, found.isEmpty {
            period = .hour
            result = await values(start: start, end: end, period: period)
        }
        guard !Task.isCancelled else {
            return
        }
        let periodStart = StatisticsClearRange.periodStart(start, period: period)
        switch result {
        case let .success(found):
            preview = Preview(period: period, start: periodStart, values: found)
        case let .failure(error):
            preview = Preview(period: period, start: periodStart, values: [])
            failure = error.message ?? panelStrings.errorLabel
        }
    }

    private func values(
        start: Date,
        end: Date,
        period: ToolsStatisticsPeriod
    ) async -> Result<[ToolsStatisticValue], SystemPagesServerError> {
        await host.systemPages(StatisticsClearRange.previewRequest(
            statisticId: statistic.id,
            start: start,
            end: end,
            period: period,
            meanType: statistic.meanType
        )).map { ToolsStatisticValue.values(of: statistic.id, in: $0) }
    }

    /// `recorder/clear_statistics` with the statistic and the range; the sheet is left once it is
    /// done.
    private func delete() async {
        guard let start, let end, isValid else {
            return
        }
        isBusy = true
        failure = nil
        let result = await host.systemPages(.clearStatistics(
            statisticIds: [statistic.id],
            range: DateInterval(start: start, end: end)
        ))
        isBusy = false
        switch result {
        case .success:
            dismiss()
        case let .failure(error):
            failure = error.message ?? panelStrings.errorLabel
        }
    }
}

#Preview {
    NavigationStack {
        DashboardStatisticsClearRangeView(
            host: DashboardSystemPagesPreviewHost(),
            statistic: ToolsStatistic(id: "sensor.coffee_machine_energy", unit: "kWh", hasSum: true),
            name: "Coffee machine Energy"
        )
    }
}
