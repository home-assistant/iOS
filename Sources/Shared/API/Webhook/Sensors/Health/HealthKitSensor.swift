#if os(iOS) && !targetEnvironment(macCatalyst)
import Foundation
import PromiseKit

public final class HealthKitSensor: SensorProvider {
    /// HealthKit is happy to run these in parallel, but a few at a time keeps a sensor update from
    /// scheduling well over a hundred queries at once.
    private static let maximumConcurrentQueries = 8

    private static let reportedMetricsKey = "healthSensorsReported"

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
            return .value(reportsUnreadableMetrics ? metrics.map { Self.sensor(metric: $0, result: nil) } : [])
        }

        let signaler: HealthKitSensorUpdateSignaler = request.dependencies.updateSignaler(for: self)
        signaler.observe(metrics: metrics.filter { Current.sensors.isEnabledForAnyServer(uniqueID: $0.uniqueID) })

        let now = Current.date()
        let (promise, seal) = Promise<[WebhookSensor]>.pending()

        Task {
            let values = await Self.values(for: metrics, now: now)
            let states = Dictionary(uniqueKeysWithValues: values.map { ($0.metric.uniqueID, $0) })

            // A read HealthKit refused isn't the same as "no samples", and happens on every update that
            // lands while the device is locked, so those keep their state instead of going unavailable.
            let unreadable = Set(values.filter(\.isUnreadable).map(\.metric.uniqueID))
            let reported = reportsUnreadableMetrics ? metrics : metrics.filter { !unreadable.contains($0.uniqueID) }

            seal.fulfill(reported.map { Self.sensor(metric: $0, result: states[$0.uniqueID]) })
        }

        return promise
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

    private static func values(for metrics: [HealthKitMetric], now: Date) async -> [HealthSensorValue] {
        await withTaskGroup(of: HealthSensorValue.self) { group in
            var pending = metrics.makeIterator()
            var started = 0

            while started < maximumConcurrentQueries, let metric = pending.next() {
                group.addTask { await self.value(for: metric, now: now) }
                started += 1
            }

            var values = [HealthSensorValue]()
            while let value = await group.next() {
                values.append(value)
                if let metric = pending.next() {
                    group.addTask { await self.value(for: metric, now: now) }
                }
            }
            return values
        }
    }

    private static func value(for metric: HealthKitMetric, now: Date) async -> HealthSensorValue {
        guard Current.sensors.isEnabledForAnyServer(uniqueID: metric.uniqueID) else {
            return HealthSensorValue(metric: metric, value: nil)
        }

        let calendar = Current.calendar()
        let start: Date
        switch metric.aggregation {
        case .cumulativeSum:
            start = calendar.startOfDay(for: now)
        case .completedDailySums:
            let today = calendar.startOfDay(for: now)
            start = calendar.date(byAdding: .day, value: -metric.lookbackDays, to: today) ?? today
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
            if metric.aggregation == .completedDailySums {
                return try await completedDailyValue(for: metric, start: start, now: now, calendar: calendar)
            }
            let value = try await Current.healthKitService.queryValue(metric, start, now)
            return HealthSensorValue(metric: metric, value: value)
        } catch {
            // Not an error case: HealthKit refuses reads whenever the device is locked.
            Current.Log.info("could not read Apple Health metric \(metric.uniqueID): \(error)")
            return HealthSensorValue(metric: metric, value: nil, isUnreadable: true)
        }
    }

    private static func completedDailyValue(
        for metric: HealthKitMetric,
        start: Date,
        now: Date,
        calendar: Calendar
    ) async throws -> HealthSensorValue {
        // Freeze the time zone for the entire query and its date labels.
        let timeZone = calendar.timeZone
        var calendar = Calendar(identifier: calendar.identifier)
        calendar.timeZone = timeZone
        let today = calendar.startOfDay(for: now)
        let yesterday = calendar.date(byAdding: .day, value: -1, to: today)
        let totals = try await Current.healthKitService.queryDailySums(metric, start, today, calendar)

        // The user may have turned history off while HealthKit was reading it.
        guard Current.sensors.isEnabledForAnyServer(uniqueID: metric.uniqueID) else {
            return HealthSensorValue(metric: metric, value: nil)
        }

        let formatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = calendar.timeZone
        formatter.dateFormat = "yyyy-MM-dd"

        var dailyTotals = [String: Int]()
        for (date, total) in totals where date >= start && date < today {
            if total.isFinite, total >= 0, let steps = Int(exactly: total.rounded()) {
                dailyTotals[formatter.string(from: date)] = steps
            }
        }

        let completedDate = yesterday.map { formatter.string(from: $0) }
        let value = completedDate.flatMap { dailyTotals[$0] }.map(Double.init)
        return HealthSensorValue(
            metric: metric,
            value: value,
            dailyTotals: dailyTotals,
            completedDate: completedDate
        )
    }

    private static func sensor(metric: HealthKitMetric, result: HealthSensorValue?) -> WebhookSensor {
        let state: Any = result?.value.map { metric.state(for: $0) } ?? "unavailable"
        let sensor = WebhookSensor(
            name: metric.name,
            uniqueID: metric.uniqueID,
            icon: metric.icon,
            state: state,
            unit: metric.unit,
            stateClass: metric.stateClass
        )
        sensor.DeviceClass = metric.deviceClass
        if metric.aggregation == .completedDailySums {
            // Explicitly clear a previously reported history when the user disables the metric.
            var attributes: [String: Any] = ["daily_totals": result?.dailyTotals ?? [:]]
            if let date = result?.completedDate {
                attributes["date"] = date
            }
            sensor.Attributes = attributes
        }
        return sensor
    }
}
#endif
