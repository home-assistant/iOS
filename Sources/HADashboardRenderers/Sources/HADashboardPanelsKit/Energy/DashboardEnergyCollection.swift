import HADashboardUIKit
import SwiftUI

/// What the energy cards of one collection (`collection_key`) on a dashboard share, as the
/// frontend's `getEnergyDataCollection` does: the period they show, whether it is compared with
/// the one before, whether sources are combined, and the statistics read over it, which the
/// energy page reads the same way.
///
/// It opens on today, as the energy page does. An `energy-date-selection` card in the same
/// collection moves it.
@MainActor
final class DashboardEnergyCollection: ObservableObject {
    @Published var range: EnergyDateRange
    @Published var isComparing = false
    /// The date selection's combine-sources switch, `nil` until one is shown.
    @Published var combinesSources: Bool?
    @Published private(set) var data: DashboardEnergyData?
    @Published private(set) var hasFailed = false
    @Published private(set) var isLoading = false

    private let timeZone: TimeZone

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

    /// What the cards of the collection are read again for: the period, and what is measured.
    func loadKey(_ preferences: EnergyDashboardPreferences) -> DashboardEnergyLoadKey {
        DashboardEnergyLoadKey(range: range, isComparing: isComparing, preferences: preferences)
    }

    /// Reads the statistics over the period, as the energy page does. Several cards ask at once
    /// when they appear: the first reads, the others wait for it.
    func load(host: some DashboardPanelsHost) async {
        let preferences = host.energyPreferences
        let key = loadKey(preferences)
        guard !EnergyDashboardStrategy.needsSetup(preferences) else {
            return
        }
        guard loadedKey != key else {
            // Back to what is shown: what was being read instead is not wanted any more.
            if loadingKey != nil {
                loads += 1
                loadingKey = nil
                isLoading = false
            }
            return
        }
        guard loadingKey != key else {
            return
        }
        loads += 1
        let load = loads
        loadingKey = key
        isLoading = true
        let range = range
        let period = period
        let isComparing = isComparing
        let info = await host.energyInfo()
        let statistics = preferences.referencedStatistics(info: info)
        async let changes = host.energyChanges(of: statistics, in: range, period: period)
        async let metadata = host.statisticsMetadata(of: statistics)
        var compareChanges: EnergyChanges?
        if isComparing {
            compareChanges = await host.energyChanges(
                of: statistics,
                in: range.compareRange(.previous, calendar: calendar),
                period: period
            )
        }
        let (loaded, loadedMetadata) = await (changes, metadata)
        // The cards moved on to another period meanwhile, and are read for it.
        guard load == loads else {
            return
        }
        loadingKey = nil
        isLoading = false
        guard let loaded else {
            hasFailed = data == nil
            return
        }
        data = DashboardEnergyData(
            changes: loaded,
            compareChanges: compareChanges,
            metadata: loadedMetadata,
            info: info
        )
        hasFailed = false
        loadedKey = key
    }

    /// The period last read, so that the cards of one collection read it once.
    private var loadedKey: DashboardEnergyLoadKey?
    /// The period being read. Another one asked for meanwhile takes its place.
    private var loadingKey: DashboardEnergyLoadKey?
    /// How many times the statistics were asked for: only the last answer counts.
    private var loads = 0
}
