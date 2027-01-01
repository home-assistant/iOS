import HADashboardUIKit
import SwiftUI

/// Adjusting a statistic's sum (`dialog-statistics-adjust-sum`), in a sheet's stack, in two steps
/// as the frontend's dialog: first the periods around a moment that is picked (or the ten that
/// changed the most, with Outliers), each with how much the statistic changed over it; then the
/// period picked, with the new value to give its change, and Adjust.
///
/// An adjustment cannot be taken back. As in the frontend, Adjust is what confirms it: it is only
/// offered once a new value is written.
struct DashboardStatisticsAdjustSumView<Host: DashboardSystemPagesHost>: View {
    @Environment(\.dashboardSystemPagesStrings) private var pagesStrings
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @Environment(\.dashboardPanelNow) private var now
    @Environment(\.locale) private var locale
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var host: Host
    @State private var moment: Date?
    /// The periods listed; `nil` while they are read.
    @State private var values: [ToolsStatisticValue]?
    @State private var isShowingOutliers = false
    /// The adjustments made while the sheet is open, by period.
    @State private var adjusted: [String: Double] = [:]
    @State private var chosen: ToolsStatisticValue?
    @State private var amount: Double?
    /// The amount the period was chosen with, which a new value has to differ from.
    @State private var initialAmount: Double?
    @State private var isBusy = false
    @State private var failure: String?
    @State private var notice: String?
    /// Counts the reads, so that an answer that comes after a newer read was started is dropped.
    @State private var reads = 0
    private let statistic: ToolsStatistic

    init(host: Host, statistic: ToolsStatistic) {
        self.host = host
        self.statistic = statistic
    }

    private var strings: SystemPagesToolsStrings {
        pagesStrings.tools
    }

    /// The unit the statistic is shown in (`getDisplayUnit`): its entity's, else the stored one.
    private var unit: String? {
        if let entity = host.context.states.entity(statistic.id) {
            return entity.attributes.dictionary["unit_of_measurement"] as? String
        }
        return statistic.unit
    }

    private var precision: Int {
        StatisticsSumAdjustment.precision(displayPrecision: host.context.hass.entities[statistic.id]?.displayPrecision)
    }

    private var isDirty: Bool {
        chosen != nil && amount != initialAmount
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
                if let chosen {
                    adjust(chosen)
                } else {
                    pick
                }
            }
            .padding(DesignSystem.Spaces.two)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .scrollDismissesKeyboard(.interactively)
        .dashboardBottomButtons {
            footer
        }
        .navigationTitle(strings.statisticsAdjustTitle)
        .navigationBarTitleDisplayMode(.inline)
        .interactiveDismissDisabled(isDirty || isBusy)
        .systemPagesFailureAlert($failure)
        .task {
            if moment == nil {
                moment = StatisticsSumAdjustment.initialMoment(now: now ?? Date())
            }
        }
        .task(id: moment) {
            guard moment != nil else {
                return
            }
            isShowingOutliers = false
            await refresh()
        }
    }

    // MARK: Picking a period

    @ViewBuilder private var pick: some View {
        if let notice {
            HAAlertView(notice, alertType: .success)
        }
        Text(strings.statisticsAdjustInfo)
        statisticLine
        HADateTimeInput(value: $moment, label: strings.statisticsAdjustPickATime)
        if let values {
            if values.isEmpty {
                Text(strings.statisticsAdjustNone)
                    .haTextStyle(.secondary)
            } else {
                HAGroupedList {
                    ForEach(values) { value in
                        HAListItemButton(
                            headline: format(value.change ?? 0, digits: digits(of: value)),
                            supportingText: format(value.startDate)
                        ) {
                            choose(value)
                        }
                    }
                }
                .accessibilityLabel(strings.statisticsAdjustValues)
            }
        } else {
            ProgressView()
                .frame(maxWidth: .infinity, minHeight: 120)
        }
    }

    private var statisticLine: some View {
        (Text(strings.statisticsAdjustStatistic).bold() + Text(" \(statistic.id)"))
            .textSelection(.enabled)
    }

    // MARK: Adjusting it

    @ViewBuilder
    private func adjust(_ value: ToolsStatisticValue) -> some View {
        statisticLine
        HAGroupedList {
            HAListItemValue(label: strings.statisticsAdjustStart, value: format(value.startDate))
            HAListItemValue(label: strings.statisticsAdjustEnd, value: format(value.endDate))
        }
        HANumberInput(
            label: strings.statisticsAdjustNewValue,
            value: $amount,
            mode: .box,
            step: pow(10, -Double(digits(of: value))),
            unit: unit,
            isDisabled: isBusy
        )
    }

    @ViewBuilder private var footer: some View {
        HStack(spacing: DesignSystem.Spaces.two) {
            if chosen != nil {
                Button {
                    clearChosen()
                } label: {
                    Text(strings.back)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.secondaryButton)
                .disabled(isBusy)
                Button {
                    Task {
                        await adjustSum()
                    }
                } label: {
                    HStack {
                        if isBusy {
                            ProgressView()
                        }
                        Text(strings.statisticsAdjustAdjust)
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.primaryButton)
                .disabled(isBusy || !isDirty || amount == nil)
            } else {
                Button {
                    isShowingOutliers = true
                    Task {
                        await refresh()
                    }
                } label: {
                    Text(strings.statisticsAdjustOutliers)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.secondaryButton)
                Button {
                    dismiss()
                } label: {
                    Text(panelStrings.closeLabel)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.primaryButton)
            }
        }
    }

    private func digits(of value: ToolsStatisticValue) -> Int {
        StatisticsSumAdjustment.fractionDigits(of: value.change, precision: precision)
    }

    private func format(_ number: Double, digits: Int) -> String {
        let text = number.formatted(.number.precision(.fractionLength(digits)).locale(locale))
        guard let unit, !unit.isEmpty else {
            return text
        }
        return "\(text) \(unit)"
    }

    private func format(_ date: Date) -> String {
        host.context.presenter.dateTimeText(date)
    }

    private func choose(_ value: ToolsStatisticValue) {
        let growth = StatisticsSumAdjustment.rounded(value.change ?? 0, precision: precision)
        chosen = value
        amount = growth
        initialAmount = growth
        notice = nil
    }

    private func clearChosen() {
        chosen = nil
        amount = nil
        initialAmount = nil
    }

    // MARK: The server

    private func periods(
        in range: DateInterval,
        _ period: ToolsStatisticsPeriod
    ) async -> Result<[ToolsStatisticValue], SystemPagesServerError> {
        await host.systemPages(.statisticsDuringPeriod(
            start: range.start,
            end: range.end,
            statisticIds: [statistic.id],
            period: period,
            types: nil
        )).map { ToolsStatisticValue.values(of: statistic.id, in: $0) }
    }

    /// Reads the periods around the moment, or the outliers, the adjustments made here written
    /// over what the server still answers.
    private func refresh() async {
        reads += 1
        let read = reads
        values = nil
        let result = isShowingOutliers ? await readOutliers() : await readAround()
        guard read == reads else {
            return
        }
        switch result {
        case let .success(found):
            values = found
        case let .failure(error):
            values = []
            failure = strings.statisticsAdjustLoadFailed(error.message ?? "")
        }
    }

    /// The hourly periods around the moment, or its five-minute ones when there are any: five of
    /// either. There are no five-minute ones without hourly ones.
    private func readAround() async -> Result<[ToolsStatisticValue], SystemPagesServerError> {
        guard let moment else {
            return .success([])
        }
        let limit = StatisticsSumAdjustment.listed
        switch await periods(in: StatisticsSumAdjustment.hourRange(around: moment), .hour) {
        case let .failure(error):
            return .failure(error)
        case let .success(hours):
            let hours = StatisticsSumAdjustment.applying(adjusted, to: Array(hours.prefix(limit)))
            guard !hours.isEmpty else {
                return .success([])
            }
            return await periods(in: StatisticsSumAdjustment.fiveMinuteRange(around: moment), .fiveMinutes)
                .map { fiveMinutes in
                    let fiveMinutes = StatisticsSumAdjustment.applying(adjusted, to: Array(fiveMinutes.prefix(limit)))
                    return fiveMinutes.isEmpty ? hours : fiveMinutes
                }
        }
    }

    /// The ten periods of all time that changed the most.
    private func readOutliers() async -> Result<[ToolsStatisticValue], SystemPagesServerError> {
        let all = DateInterval(start: Date(timeIntervalSince1970: 0), end: now ?? Date())
        switch await periods(in: all, .hour) {
        case let .failure(error):
            return .failure(error)
        case let .success(hours):
            guard !hours.isEmpty else {
                return .success([])
            }
            return await periods(in: all, .fiveMinutes).map { fiveMinutes in
                StatisticsSumAdjustment.outliers(
                    hours: StatisticsSumAdjustment.applying(adjusted, to: hours),
                    fiveMinutes: StatisticsSumAdjustment.applying(adjusted, to: fiveMinutes)
                )
            }
        }
    }

    /// `recorder/adjust_sum_statistics` with the difference between the new value and the
    /// period's stored change; then the periods again.
    private func adjustSum() async {
        guard let chosen, let amount else {
            return
        }
        isBusy = true
        let result = await host.systemPages(StatisticsSumAdjustment.request(
            statisticId: statistic.id,
            value: chosen,
            newValue: amount,
            unit: unit
        ))
        isBusy = false
        switch result {
        case .success:
            notice = strings.statisticsAdjustDone
            adjusted[chosen.key] = amount
            clearChosen()
            await refresh()
        case let .failure(error):
            failure = strings.statisticsAdjustFailed(error.message ?? "")
        }
    }
}

#Preview {
    NavigationStack {
        DashboardStatisticsAdjustSumView(
            host: DashboardSystemPagesPreviewHost(),
            statistic: ToolsStatistic(id: "sensor.coffee_machine_energy", unit: "kWh", source: "recorder", hasSum: true)
        )
    }
}
