#if os(tvOS)
import SwiftUI

/// What the energy cards of one collection (`collection_key`) share, as the frontend's
/// `getEnergyDataCollection` does: the period they show, whether it is compared with the one before, whether
/// sources are combined, and the statistics read over it.
///
/// It opens on today. An `energy-date-selection` card in the same collection moves it.
@MainActor
final class TVEnergyCollection: ObservableObject {
    /// How often the statistics are read again: the recorder adds to them every five minutes.
    private static let refreshInterval: Duration = .seconds(300)

    @Published private(set) var range: EnergyDateRange {
        didSet {
            if range != oldValue {
                forget()
            }
        }
    }

    @Published var isComparing = false
    /// The date selection's switch. `nil` until one was used.
    @Published var combinesSources: Bool?
    @Published private(set) var data: TVEnergyData?
    @Published private(set) var hasFailed = false
    /// The means of the live meters in kW, by statistic, once a card has asked for them.
    @Published private(set) var power: [String: [DashboardStatisticsPoint]]?
    /// Whether the meters' means could not be read, and there are none from before.
    @Published private(set) var hasPowerFailed = false

    private let timeZone: TimeZone
    /// Whether the period is the one today is in, which it then stays after midnight.
    private var followsToday = true
    private var loading: (key: String, task: Task<Void, Never>)?
    private var loadingPower: (key: String, task: Task<Void, Never>)?

    init(timeZone: TimeZone, now: Date = Date()) {
        self.timeZone = timeZone
        var calendar = Calendar.current
        calendar.timeZone = timeZone
        self.range = EnergyRangePreset.today.initialRange(now: now, calendar: calendar, midnightRollover: false)
    }

    var calendar: Calendar {
        var calendar = Calendar.current
        calendar.timeZone = timeZone
        return calendar
    }

    var period: EnergyStatisticsPeriod {
        range.suggestedPeriod(calendar: calendar)
    }

    /// The parts the live meters are read in: enough to see the shape of a day, and few enough to draw.
    var powerPeriod: HADashboardStatisticsGraphPeriod {
        DashboardStatisticsRequest.powerPeriod(over: range)
    }

    // MARK: - The period

    func show(_ range: EnergyDateRange, now: Date = Date()) {
        followsToday = range.start <= now && now <= range.end
        self.range = range
    }

    /// The stretch before or after.
    func move(forward: Bool) {
        show(range.shifted(forward: forward, calendar: calendar))
    }

    /// The stretch of another length that holds what is shown: the one today is in, where today is shown.
    func show(_ length: EnergyPeriod, now: Date = Date()) {
        let moment = range.start <= now && now <= range.end ? now : range.start
        let interval = length.interval(containing: moment, calendar: calendar)
        show(EnergyDateRange(start: interval.start, end: interval.end.addingTimeInterval(-0.001)), now: now)
    }

    /// Which length the stretch has, when it is one of those offered.
    var length: EnergyPeriod? {
        EnergyPeriod.allCases.first { length in
            let interval = length.interval(containing: range.start, calendar: calendar)
            return EnergyDateRange(start: interval.start, end: interval.end.addingTimeInterval(-0.001)) == range
        }
    }

    // MARK: - Reading

    /// What was read of another period is not this one's, nor is what is being read.
    private func forget() {
        loading?.task.cancel()
        loading = nil
        loadingPower?.task.cancel()
        loadingPower = nil
        data = nil
        power = nil
        hasFailed = false
        hasPowerFailed = false
    }

    /// What the cards read again for.
    var loadKey: String {
        "\(range.start.timeIntervalSince1970)|\(range.end.timeIntervalSince1970)|\(isComparing)"
    }

    /// Reads the statistics, and again as they grow, for as long as the task runs. Several cards ask at once:
    /// one reads, and the others wait for it.
    func follow(_ context: DashboardContext, readsPower: Bool = false) async {
        while !Task.isCancelled {
            let now = Date()
            if followsToday, range.end < now {
                range = range.containingNow(now, calendar: calendar)
                // The new period is another task's.
                return
            }
            async let statistics: Void = load(context)
            if readsPower {
                await loadPower(context)
            }
            await statistics
            try? await Task.sleep(for: Self.refreshInterval)
        }
    }

    /// The time the statistics were last read is part of what is asked, in steps of the interval, so that the
    /// cards that ask in turn have one answer.
    private func key(_ context: DashboardContext, now: Date = Date()) -> String {
        let turn = Int(now.timeIntervalSince1970 / Double(Self.refreshInterval.components.seconds))
        return "\(loadKey)|\(turn)|\(context.energyPreferences.allStatistics)"
    }

    private func load(_ context: DashboardContext) async {
        let key = key(context)
        if let loading, loading.key == key {
            return await loading.task.value
        }
        loading?.task.cancel()
        let task = Task { await read(context) }
        loading = (key, task)
        await task.value
    }

    private func read(_ context: DashboardContext) async {
        let preferences = context.energyPreferences
        guard !EnergyDashboardStrategy.needsSetup(preferences) else {
            return
        }
        let range = range
        let info = await context.loadEnergyInfo()
        let statistics = preferences.referencedStatistics(info: info)
        async let metadata = context.loadStatisticsMetadata(statistics)
        async let current = changes(of: statistics, in: range, context: context)
        async let compared = isComparing
            ? changes(of: statistics, in: range.compareRange(.previous, calendar: calendar), context: context) : nil
        let (changes, compareChanges) = await (current, compared)
        let read = await metadata
        guard !Task.isCancelled else {
            return
        }
        guard let changes else {
            hasFailed = data == nil
            return
        }
        data = TVEnergyData(changes: changes, compareChanges: compareChanges, metadata: read, info: info)
            .withWaterInLitres(preferences)
        hasFailed = false
    }

    private func changes(
        of statistics: [String],
        in range: EnergyDateRange,
        context: DashboardContext
    ) async -> EnergyChanges? {
        guard !statistics.isEmpty else {
            return EnergyChanges(byStatistic: [:])
        }
        let read = await context.loadStatisticsDuringPeriod(DashboardStatisticsRequest(
            statisticIds: statistics,
            start: range.start,
            end: range.end,
            period: HADashboardStatisticsGraphPeriod(period),
            types: [.change],
            units: ["energy": "kWh"]
        ))
        return read.map { read in
            EnergyChanges(byStatistic: read.mapValues { points in
                points.compactMap { point in
                    point.change.map { EnergyChanges.Change(start: point.start, value: $0) }
                }
            })
        }
    }

    private func loadPower(_ context: DashboardContext) async {
        let key = key(context)
        if let loadingPower, loadingPower.key == key {
            return await loadingPower.task.value
        }
        loadingPower?.task.cancel()
        let task = Task {
            let request = DashboardStatisticsRequest.power(of: context.energyPreferences, over: range)
            let read: [String: [DashboardStatisticsPoint]]? = if let request {
                await context.loadStatisticsDuringPeriod(request)
            } else {
                [:]
            }
            guard !Task.isCancelled else {
                return
            }
            power = read ?? power
            hasPowerFailed = power == nil
        }
        loadingPower = (key, task)
        await task.value
    }
}

extension HADashboardStatisticsGraphPeriod {
    init(_ period: EnergyStatisticsPeriod) {
        self = switch period {
        case .fiveMinutes: .fiveMinutes
        case .hour: .hour
        case .day: .day
        case .month: .month
        }
    }
}

extension TVEnergyData {
    private static let litresPerCubicMetre = 1000.0

    /// Water kept in cubic metres is shown in litres, as in the frontend: a day's is a fraction of one.
    func withWaterInLitres(_ preferences: EnergyDashboardPreferences) -> TVEnergyData {
        let meters = Set(
            (preferences.waterSources.map(\.statistic) + preferences.waterDevices.map(\.statistic))
                .filter {
                    metadata[$0]?.unit == "m³"
                }
        )
        guard !meters.isEmpty else {
            return self
        }
        func scaled(_ changes: EnergyChanges) -> EnergyChanges {
            var byStatistic = changes.byStatistic
            for meter in meters {
                byStatistic[meter] = byStatistic[meter]?.map {
                    EnergyChanges.Change(start: $0.start, value: $0.value * Self.litresPerCubicMetre)
                }
            }
            return EnergyChanges(byStatistic: byStatistic)
        }
        var data = self
        data.changes = scaled(changes)
        data.compareChanges = compareChanges.map(scaled)
        for meter in meters {
            data.metadata[meter] = DashboardStatisticMetadata(
                statisticId: meter,
                name: metadata[meter]?.name,
                unit: "L",
                hasMean: false,
                hasSum: true
            )
        }
        return data
    }
}
#endif
