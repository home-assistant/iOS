#if os(iOS) && !targetEnvironment(macCatalyst)
import Foundation
import PromiseKit

public final class HealthKitSensor: SensorProvider {
    /// HealthKit is happy to run these in parallel, but a few at a time keeps a sensor update from
    /// scheduling well over a hundred queries at once.
    private static let maximumConcurrentQueries = 8

    private static let reportedMetricsKey = "healthSensorsReported"
    private static let dailyMaximaKey = "healthSensorsDailyMaxima"
    private static let dailyMaximaLock = NSLock()
    /// In-process request generations and per-metric availability for overlapping reads (protected by
    /// `dailyMaximaLock`). Kept separate from persisted day/maxima so a backward system-clock correction
    /// or relaunch never makes new reads look stale.
    private static var nextRequestGeneration: UInt64 = 0
    private static var latestCommittedGeneration: UInt64 = 0
    private static var latestCommittedStates: [String: Double?] = [:]

    static func resetRuntimeStateForTesting() {
        dailyMaximaLock.lock()
        nextRequestGeneration = 0
        latestCommittedGeneration = 0
        latestCommittedStates = [:]
        dailyMaximaLock.unlock()
    }

    private static func allocateGeneration() -> UInt64 {
        dailyMaximaLock.lock()
        defer { dailyMaximaLock.unlock() }
        nextRequestGeneration += 1
        return nextRequestGeneration
    }

    public let request: SensorProviderRequest

    public init(request: SensorProviderRequest) {
        self.request = request
    }

    public static func isHealthSensor(uniqueID: String?) -> Bool {
        guard let uniqueID else { return false }
        return HealthKitMetric.metric(uniqueID: uniqueID) != nil
    }

    public func sensors() -> Promise<[WebhookSensor]> {
        let metrics = Self.reportedMetrics()
        guard !metrics.isEmpty else {
            return .value([])
        }

        // Registration is the only update that can tell Home Assistant to disable an entity, so it has to
        // carry every metric — including the ones HealthKit wouldn't read.
        let reportsUnreadableMetrics = request.reason == .registration

        guard Current.healthKitService.isAvailable() else {
            return .value(reportsUnreadableMetrics ? metrics.map { Self.sensor(metric: $0, value: nil) } : [])
        }

        let signaler: HealthKitSensorUpdateSignaler = request.dependencies.updateSignaler(for: self)
        signaler.observe(metrics: metrics.filter { Current.sensors.isEnabledForAnyServer(uniqueID: $0.uniqueID) })

        let now = Current.date()
        let calendar = HealthKitService.fixedCalendarSnapshot(from: Current.calendar(), at: now)
        let generation = Self.allocateGeneration()
        let (promise, seal) = Promise<[WebhookSensor]>.pending()

        Task {
            let values = await HealthKitService.$queryCalendar.withValue(calendar) {
                await Self.values(for: metrics, now: now, calendar: calendar)
            }
            let rawStates = values.reduce(into: [String: Double]()) { result, value in
                if let number = value.value {
                    result[value.metric.uniqueID] = number
                }
            }

            // A read HealthKit refused isn't the same as "no samples", and happens on every update that
            // lands while the device is locked, so those keep their state instead of going unavailable.
            let unreadable = Set(values.filter(\.isUnreadable).map(\.metric.uniqueID))
            let reported = reportsUnreadableMetrics ? metrics : metrics.filter { !unreadable.contains($0.uniqueID) }
            // Hold the lock through promise fulfillment so overlapping updates publish in the exact
            // order they clamp and persist their daily high-water marks.
            Self.fulfillClampedSensors(
                rawStates: rawStates,
                metrics: metrics,
                reported: reported,
                generation: generation,
                now: now,
                calendar: calendar,
                seal: seal
            )
        }

        return promise
    }

    private static func fulfillClampedSensors(
        rawStates: [String: Double],
        metrics: [HealthKitMetric],
        reported: [HealthKitMetric],
        generation: UInt64,
        now: Date,
        calendar: Calendar,
        seal: Resolver<[WebhookSensor]>
    ) {
        let reportedIDs = Set(reported.map(\.uniqueID))
        dailyMaximaLock.lock()
        let states = clampDailyTotalsLocked(
            rawStates,
            metrics: metrics,
            reportedIDs: reportedIDs,
            generation: generation,
            now: now,
            calendar: calendar
        )
        let sensors = reported.map { sensor(metric: $0, value: states[$0.uniqueID]) }
        seal.fulfill(sensors)
        dailyMaximaLock.unlock()
    }

    /// The metrics worth putting on the wire: everything currently enabled, plus anything that was
    /// enabled at some point, so a sensor the user turns off goes unavailable in Home Assistant instead
    /// of silently keeping its last value.
    private static func reportedMetrics() -> [HealthKitMetric] {
        let prefs = Current.settingsStore.prefs
        var reported = Set(prefs.object(forKey: reportedMetricsKey) as? [String] ?? [])

        let enabled = HealthKitMetric.all
            .filter { Current.sensors.isEnabledForAnyServer(uniqueID: $0.uniqueID) }
            .map(\.uniqueID)

        if !Set(enabled).isSubset(of: reported) {
            reported.formUnion(enabled)
            prefs.set(Array(reported), forKey: reportedMetricsKey)
        }

        return HealthKitMetric.all.filter { reported.contains($0.uniqueID) }
    }

    private static func values(
        for metrics: [HealthKitMetric],
        now: Date,
        calendar: Calendar
    ) async -> [HealthSensorValue] {
        await withTaskGroup(of: HealthSensorValue.self) { group in
            var pending = metrics.makeIterator()
            var started = 0

            while started < maximumConcurrentQueries, let metric = pending.next() {
                group.addTask { await self.value(for: metric, now: now, calendar: calendar) }
                started += 1
            }

            var values = [HealthSensorValue]()
            while let value = await group.next() {
                values.append(value)
                if let metric = pending.next() {
                    group.addTask { await self.value(for: metric, now: now, calendar: calendar) }
                }
            }
            return values
        }
    }

    private static func value(for metric: HealthKitMetric, now: Date, calendar: Calendar) async -> HealthSensorValue {
        guard Current.sensors.isEnabledForAnyServer(uniqueID: metric.uniqueID) else {
            return HealthSensorValue(metric: metric, value: nil)
        }

        let start: Date
        switch metric.aggregation {
        case .cumulativeSum:
            start = calendar.startOfDay(for: now)
        case let .activitySummary(field):
            // Progress is today's or nothing. A goal is worth carrying over from the latest summary, so
            // it doesn't read unavailable every night until the first sample creates the new day's.
            let today = calendar.startOfDay(for: now)
            if field.isGoal {
                start = calendar.date(byAdding: .day, value: -metric.lookbackDays, to: today) ?? today
            } else {
                start = today
            }
        case .mostRecent:
            start = calendar.date(byAdding: .day, value: -metric.lookbackDays, to: now)
                ?? calendar.startOfDay(for: now)
        case .sleep:
            // Whole sleep days, so the night found is never one cut in half by the window's start.
            let sleepDay = HealthKitSleepSummary.sleepDayStart(containing: now, calendar: calendar)
            start = calendar.date(byAdding: .day, value: -metric.lookbackDays, to: sleepDay) ?? sleepDay
        }

        do {
            let value = try await Current.healthKitService.queryValue(metric, start, now)
            return HealthSensorValue(metric: metric, value: value)
        } catch {
            // Not an error case: HealthKit refuses reads whenever the device is locked.
            Current.Log.info("could not read Apple Health metric \(metric.uniqueID): \(error)")
            return HealthSensorValue(metric: metric, value: nil, isUnreadable: true)
        }
    }

    /// HealthKit can revise a day's cumulative sum downward when sources reconcile (for example,
    /// when Apple Watch samples supersede iPhone ones). `total_increasing` sensors treat a drop of
    /// more than 10% as a meter reset and double-count the new value in Home Assistant statistics,
    /// and smaller drops log warnings, so daily `totalIncreasing` totals hold their same-day high
    /// until the local calendar day rolls over. Caller must hold `dailyMaximaLock`.
    private static func clampDailyTotalsLocked(
        _ states: [String: Double],
        metrics: [HealthKitMetric],
        reportedIDs: Set<String>,
        generation: UInt64,
        now: Date,
        calendar: Calendar
    ) -> [String: Double] {
        let totalIncreasingIDs = Set(metrics.filter { $0.stateClass == .totalIncreasing }.map(\.uniqueID))
        guard !totalIncreasingIDs.isEmpty else {
            return states
        }

        let prefs = Current.settingsStore.prefs
        let stored = prefs.dictionary(forKey: dailyMaximaKey)
        let storedValues = stored?["values"] as? [String: Double] ?? [:]

        // Order overlapping reads by in-process generation rather than wall-clock timestamps, so a
        // backward clock adjustment or relaunch never marks fresh reads stale while delayed older
        // reads carry the newer committed states without restoring unavailable or refused metrics.
        if generation < latestCommittedGeneration {
            return staleReplacementStatesLocked(
                states,
                totalIncreasingIDs: totalIncreasingIDs,
                storedValues: storedValues
            )
        }

        latestCommittedGeneration = generation
        let currentDay = dayKey(for: now, calendar: calendar)
        let isSameDay = stored?["day"] as? String == currentDay
        var maxima = isSameDay ? storedValues : [:]
        let (clamped, updated) = applyDailyMaxima(states, totalIncreasingIDs: totalIncreasingIDs, maxima: &maxima)
        recordCommittedStatesLocked(clamped, totalIncreasingIDs: totalIncreasingIDs, reportedIDs: reportedIDs)

        if !isSameDay || updated {
            prefs.set(["day": currentDay, "values": maxima], forKey: dailyMaximaKey)
        }

        return clamped
    }

    private static func recordCommittedStatesLocked(
        _ clamped: [String: Double],
        totalIncreasingIDs: Set<String>,
        reportedIDs: Set<String>
    ) {
        for uniqueID in totalIncreasingIDs where reportedIDs.contains(uniqueID) {
            latestCommittedStates[uniqueID] = clamped[uniqueID]
        }
    }

    private static func staleReplacementStatesLocked(
        _ states: [String: Double],
        totalIncreasingIDs: Set<String>,
        storedValues: [String: Double]
    ) -> [String: Double] {
        var preserved = states
        for uniqueID in totalIncreasingIDs where states[uniqueID] != nil {
            if let committed = latestCommittedStates[uniqueID] {
                preserved[uniqueID] = committed
            } else {
                preserved[uniqueID] = storedValues[uniqueID]
            }
        }
        return preserved
    }

    private static func applyDailyMaxima(
        _ states: [String: Double],
        totalIncreasingIDs: Set<String>,
        maxima: inout [String: Double]
    ) -> (states: [String: Double], updated: Bool) {
        var clamped = states
        var updated = false

        for uniqueID in totalIncreasingIDs {
            guard let value = states[uniqueID], value.isFinite else { continue }
            if let previous = maxima[uniqueID], value < previous {
                clamped[uniqueID] = previous
            } else if maxima[uniqueID] != value {
                maxima[uniqueID] = value
                updated = true
            }
        }

        return (clamped, updated)
    }

    private static func dayKey(for date: Date, calendar: Calendar) -> String {
        // Use a fixed Gregorian calendar in the supplied time zone so keys remain comparable if the
        // user switches preferred calendars (e.g. Japanese to Gregorian).
        var gregorian = Calendar(identifier: .gregorian)
        gregorian.timeZone = calendar.timeZone
        let components = gregorian.dateComponents([.era, .year, .month, .day], from: date)
        return String(
            format: "%04d-%04d-%02d-%02d",
            components.era ?? 0,
            components.year ?? 0,
            components.month ?? 0,
            components.day ?? 0
        )
    }

    private static func sensor(metric: HealthKitMetric, value: Double?) -> WebhookSensor {
        let state: Any = value.map { metric.state(for: $0) } ?? "unavailable"
        let sensor = WebhookSensor(
            name: metric.name,
            uniqueID: metric.uniqueID,
            icon: metric.icon,
            state: state,
            unit: metric.unit,
            stateClass: metric.stateClass
        )
        sensor.DeviceClass = metric.deviceClass
        return sensor
    }
}
#endif
