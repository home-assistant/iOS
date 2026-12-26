import Foundation
import PromiseKit
@testable import Shared
import SharedTesting
import XCTest

class HealthKitSensorTests: XCTestCase {
    private static let reportedKey = "healthSensorsReported"

    private var request: SensorProviderRequest!
    private var originalDate: (() -> Date)!
    private var originalCalendar: (() -> Calendar)!
    private var originalHealthKitService: HealthKitService!
    private var originalSensors: SensorContainer!
    private var originalServers: ServerManager!
    /// Enablement and the reported-metrics record live in the app group defaults, which other test
    /// processes on the simulator reset while this class runs.
    private var settingsStore: PrivateSettingsStore!

    private let lock = NSLock()
    private var queryCounts = [String: Int]()
    private var queryWindows = [String: (start: Date, end: Date)]()
    private var stubbedValues = [String: Double]()
    private var failingMetricIDs = Set<String>()
    private var observedMetrics = [HealthKitMetric]()
    private var healthKitChangeHandler: HealthKitService.ChangeHandler?
    private var originalDebounceInterval: TimeInterval!
    private var originalMinimumSignalInterval: TimeInterval!

    private var restingHeartRate: HealthKitMetric { .restingHeartRate }
    /// A cumulative metric to pair with the newest-sample resting heart rate.
    private var activeEnergy: HealthKitMetric!

    override func setUpWithError() throws {
        try super.setUpWithError()

        activeEnergy = try XCTUnwrap(HealthKitMetric.metric(uniqueID: "health_active_energy_burned"))

        originalDate = Current.date
        originalCalendar = Current.calendar
        originalHealthKitService = Current.healthKitService
        originalSensors = Current.sensors
        originalServers = Current.servers
        settingsStore = PrivateSettingsStore()

        request = .init(
            reason: .trigger("unit-test"),
            dependencies: .init(),
            location: nil,
            serverVersion: Version()
        )

        Current.date = { Date(timeIntervalSince1970: 1_000_000) }
        Current.calendar = { Calendar(identifier: .gregorian) }
        let servers = FakeServerManager()
        servers.addFake()
        Current.servers = servers
        Current.sensors = SensorContainer()
        SensorEnablementStore.resetForTesting()
        Current.settingsStore.prefs.removeObject(forKey: Self.reportedKey)

        // Enablement is an allowlist, so switch on the two metrics these tests report.
        Current.sensors.setEnabledForAllServers(true, forUniqueIDs: [activeEnergy.uniqueID, restingHeartRate.uniqueID])

        originalDebounceInterval = HealthKitSensorUpdateSignaler.signalDebounceInterval
        originalMinimumSignalInterval = HealthKitSensorUpdateSignaler.minimumSignalInterval
        HealthKitSensorUpdateSignaler.signalDebounceInterval = 0.05
        HealthKitSensorUpdateSignaler.minimumSignalInterval = 0.05

        stubbedValues = [activeEnergy.uniqueID: 1234, restingHeartRate.uniqueID: 62.4]
        Current.healthKitService.isAvailable = { true }
        Current.healthKitService.queryValue = { [weak self] metric, _, _ in
            guard let self else { return nil }
            recordQuery(metric.uniqueID)
            if isFailing(metric.uniqueID) {
                throw HealthKitService.HealthKitServiceError.unavailable
            }
            return stubbedValue(for: metric.uniqueID)
        }
        Current.healthKitService.queryDailySums = { [weak self] metric, start, end, _ in
            self?.recordQuery(metric.uniqueID)
            self?.recordWindow(start: start, end: end, for: metric.uniqueID)
            return [:]
        }
        Current.healthKitService.setObservedMetrics = { _, _ in }
    }

    override func tearDown() {
        HealthKitSensorUpdateSignaler.signalDebounceInterval = originalDebounceInterval
        HealthKitSensorUpdateSignaler.minimumSignalInterval = originalMinimumSignalInterval
        originalDebounceInterval = nil
        originalMinimumSignalInterval = nil
        Current.date = originalDate
        Current.calendar = originalCalendar
        Current.healthKitService = originalHealthKitService
        Current.sensors = originalSensors
        Current.servers = originalServers
        originalServers = nil
        originalDate = nil
        originalCalendar = nil
        originalHealthKitService = nil
        originalSensors = nil
        settingsStore?.restore()
        settingsStore = nil
        activeEnergy = nil
        super.tearDown()
    }

    private func recordQuery(_ uniqueID: String) {
        lock.lock()
        defer { lock.unlock() }
        queryCounts[uniqueID, default: 0] += 1
    }

    private func stubbedValue(for uniqueID: String) -> Double? {
        lock.lock()
        defer { lock.unlock() }
        return stubbedValues[uniqueID]
    }

    private func isFailing(_ uniqueID: String) -> Bool {
        lock.lock()
        defer { lock.unlock() }
        return failingMetricIDs.contains(uniqueID)
    }

    private func failReads(of uniqueID: String) {
        lock.lock()
        defer { lock.unlock() }
        failingMetricIDs.insert(uniqueID)
    }

    private func recordObservation(of metrics: [HealthKitMetric], onChange: HealthKitService.ChangeHandler? = nil) {
        lock.lock()
        defer { lock.unlock() }
        observedMetrics = metrics
        healthKitChangeHandler = onChange
    }

    private func observedMetricIDs() -> [String] {
        lock.lock()
        defer { lock.unlock() }
        return observedMetrics.map(\.uniqueID)
    }

    private func notifyHealthKitChange(completion: @escaping () -> Void) {
        lock.lock()
        let handler = healthKitChangeHandler
        lock.unlock()
        handler?(completion)
    }

    private func queryCount(_ uniqueID: String) -> Int {
        lock.lock()
        defer { lock.unlock() }
        return queryCounts[uniqueID] ?? 0
    }

    private func resetQueryCounts() {
        lock.lock()
        defer { lock.unlock() }
        queryCounts = [:]
    }

    private func recordWindow(start: Date, end: Date, for uniqueID: String) {
        lock.lock()
        defer { lock.unlock() }
        queryWindows[uniqueID] = (start: start, end: end)
    }

    private func window(_ uniqueID: String) -> (start: Date, end: Date)? {
        lock.lock()
        defer { lock.unlock() }
        return queryWindows[uniqueID]
    }

    private func generateSensors() throws -> [WebhookSensor] {
        try hang(HealthKitSensor(request: request).sensors())
    }

    private func sensor(_ metric: HealthKitMetric, in sensors: [WebhookSensor]) -> WebhookSensor? {
        sensors.first(where: { $0.UniqueID == metric.uniqueID })
    }

    func testNothingIsEnabledOrReportedUntilAMetricIsSwitchedOn() throws {
        // Undo the metrics setUp switches on, so this sees a first-launch state.
        Current.sensors = SensorContainer()
        SensorEnablementStore.resetForTesting()
        Current.settingsStore.prefs.removeObject(forKey: Self.reportedKey)

        let enabled = HealthKitMetric.all.filter { Current.sensors.isEnabledForAnyServer(uniqueID: $0.uniqueID) }
        XCTAssertTrue(enabled.isEmpty)
        XCTAssertTrue(try generateSensors().isEmpty)
        XCTAssertEqual(queryCount(activeEnergy.uniqueID), 0)
        XCTAssertEqual(queryCount(restingHeartRate.uniqueID), 0)
    }

    func testUnavailableHealthKitReportsNothingAndDoesNotQueryHealthKit() throws {
        Current.healthKitService.isAvailable = { false }

        let sensors = try generateSensors()

        XCTAssertTrue(sensors.isEmpty)
        XCTAssertEqual(queryCount(activeEnergy.uniqueID), 0)
        XCTAssertEqual(queryCount(restingHeartRate.uniqueID), 0)
    }

    func testUnavailableHealthKitStillReportsUnavailableWhenRegistering() throws {
        Current.healthKitService.isAvailable = { false }
        request.reason = .registration

        let sensors = try generateSensors()

        XCTAssertEqual(sensor(activeEnergy, in: sensors)?.State as? String, "unavailable")
        XCTAssertEqual(sensor(restingHeartRate, in: sensors)?.State as? String, "unavailable")
    }

    func testMetricHealthKitRefusesToReadIsLeftOutOfTheUpdate() throws {
        failReads(of: restingHeartRate.uniqueID)

        let sensors = try generateSensors()

        XCTAssertNil(sensor(restingHeartRate, in: sensors))
        XCTAssertEqual(sensor(activeEnergy, in: sensors)?.State as? Int, 1234)
    }

    func testMetricHealthKitRefusesToReadIsReportedUnavailableWhenRegistering() throws {
        failReads(of: restingHeartRate.uniqueID)
        request.reason = .registration

        let sensors = try generateSensors()

        XCTAssertEqual(sensor(restingHeartRate, in: sensors)?.State as? String, "unavailable")
        XCTAssertEqual(sensor(activeEnergy, in: sensors)?.State as? Int, 1234)
    }

    func testEnabledMetricsAreObservedForBackgroundDelivery() throws {
        let observed = expectation(description: "metrics observed")
        Current.healthKitService.setObservedMetrics = { [weak self] metrics, _ in
            self?.recordObservation(of: metrics)
            observed.fulfill()
        }

        _ = try generateSensors()

        wait(for: [observed], timeout: 5)
        XCTAssertEqual(observedMetricIDs().sorted(), [activeEnergy.uniqueID, restingHeartRate.uniqueID].sorted())
    }

    func testDisablingAMetricStopsObservingIt() throws {
        var observed = expectation(description: "metrics observed")
        Current.healthKitService.setObservedMetrics = { [weak self] metrics, _ in
            self?.recordObservation(of: metrics)
            observed.fulfill()
        }

        _ = try generateSensors()
        wait(for: [observed], timeout: 5)

        observed = expectation(description: "observed metrics narrowed")
        Current.sensors.setEnabledForAllServers(false, forUniqueID: restingHeartRate.uniqueID)

        _ = try generateSensors()

        wait(for: [observed], timeout: 5)
        XCTAssertEqual(observedMetricIDs(), [activeEnergy.uniqueID])
    }

    func testHealthKitReportingNewSamplesSignalsAnUpdate() throws {
        let observed = expectation(description: "metrics observed")
        Current.healthKitService.setObservedMetrics = { [weak self] metrics, onChange in
            self?.recordObservation(of: metrics, onChange: onChange)
            observed.fulfill()
        }
        let signaled = expectation(description: "update signaled")
        request.dependencies.updateSignalHandler = { _ in signaled.fulfill() }

        _ = try generateSensors()
        wait(for: [observed], timeout: 5)

        // HealthKit is only told the change was handled once the update has been asked for.
        let acknowledged = expectation(description: "HealthKit acknowledged")
        notifyHealthKitChange { acknowledged.fulfill() }

        wait(for: [signaled, acknowledged], timeout: 5)
    }

    func testUpdatesAreSpacedOutWhenHealthKitKeepsReportingChanges() throws {
        HealthKitSensorUpdateSignaler.minimumSignalInterval = 0.5

        let observed = expectation(description: "metrics observed")
        Current.healthKitService.setObservedMetrics = { [weak self] metrics, onChange in
            self?.recordObservation(of: metrics, onChange: onChange)
            observed.fulfill()
        }
        var signaled = expectation(description: "first update signaled")
        request.dependencies.updateSignalHandler = { _ in signaled.fulfill() }

        _ = try generateSensors()
        wait(for: [observed], timeout: 5)

        notifyHealthKitChange {}
        wait(for: [signaled], timeout: 5)

        signaled = expectation(description: "second update signaled")
        let secondChange = Date()
        notifyHealthKitChange {}
        wait(for: [signaled], timeout: 5)

        XCTAssertGreaterThan(Date().timeIntervalSince(secondChange), 0.3)
    }

    func testChangesArrivingTogetherAskForASingleUpdate() throws {
        // Long enough that the changes below can't land in windows of their own.
        HealthKitSensorUpdateSignaler.signalDebounceInterval = 1

        let observed = expectation(description: "metrics observed")
        Current.healthKitService.setObservedMetrics = { [weak self] metrics, onChange in
            self?.recordObservation(of: metrics, onChange: onChange)
            observed.fulfill()
        }
        let signaled = expectation(description: "update signaled")
        signaled.assertForOverFulfill = true
        request.dependencies.updateSignalHandler = { _ in signaled.fulfill() }

        _ = try generateSensors()
        wait(for: [observed], timeout: 5)

        let acknowledged = expectation(description: "every change acknowledged")
        acknowledged.expectedFulfillmentCount = 3
        for _ in 0 ..< 3 {
            notifyHealthKitChange { acknowledged.fulfill() }
        }

        wait(for: [signaled, acknowledged], timeout: 5)
    }

    func testSuccessfulDataMapsBothSensors() throws {
        let sensors = try generateSensors()

        let energy = try XCTUnwrap(sensor(activeEnergy, in: sensors))
        XCTAssertEqual(energy.Name, "Active Energy")
        XCTAssertEqual(energy.Icon, "mdi:fire")
        XCTAssertEqual(energy.UnitOfMeasurement, "kcal")
        XCTAssertEqual(energy.State as? Int, 1234)

        let heartRate = try XCTUnwrap(sensor(restingHeartRate, in: sensors))
        XCTAssertEqual(heartRate.Name, "Resting Heart Rate")
        XCTAssertEqual(heartRate.Icon, "mdi:heart-pulse")
        XCTAssertEqual(heartRate.UnitOfMeasurement, "bpm")
        XCTAssertEqual(heartRate.State as? Double, 62.4)
    }

    func testMissingDataReturnsUnavailableRows() throws {
        stubbedValues = [:]

        let sensors = try generateSensors()

        XCTAssertEqual(sensor(activeEnergy, in: sensors)?.State as? String, "unavailable")
        XCTAssertEqual(sensor(restingHeartRate, in: sensors)?.State as? String, "unavailable")
    }

    func testDisabledIndividualSensorDoesNotQueryThatMetric() throws {
        _ = try generateSensors()
        resetQueryCounts()
        Current.sensors.setEnabledForAllServers(false, forUniqueID: restingHeartRate.uniqueID)

        let sensors = try generateSensors()

        XCTAssertNotNil(sensor(activeEnergy, in: sensors))
        XCTAssertEqual(sensor(restingHeartRate, in: sensors)?.State as? String, "unavailable")
        XCTAssertEqual(queryCount(activeEnergy.uniqueID), 1)
        XCTAssertEqual(queryCount(restingHeartRate.uniqueID), 0)
    }

    func testReEnabledIndividualSensorQueriesThatMetric() throws {
        Current.sensors.setEnabledForAllServers(false, forUniqueID: restingHeartRate.uniqueID)
        _ = try generateSensors()
        resetQueryCounts()
        request.reason = .trigger(LocationUpdateTrigger.Periodic.rawValue)
        Current.date = { Date(timeIntervalSince1970: 1_000_000 + 60) }
        Current.sensors.setEnabledForAllServers(true, forUniqueID: restingHeartRate.uniqueID)

        _ = try generateSensors()

        XCTAssertEqual(queryCount(activeEnergy.uniqueID), 1)
        XCTAssertEqual(queryCount(restingHeartRate.uniqueID), 1)
    }

    func testAutomaticUpdateQueriesHealthKit() throws {
        _ = try generateSensors()
        resetQueryCounts()
        request.reason = .trigger(LocationUpdateTrigger.Periodic.rawValue)
        Current.date = { Date(timeIntervalSince1970: 1_000_000 + 60) }

        _ = try generateSensors()

        XCTAssertEqual(queryCount(activeEnergy.uniqueID), 1)
        XCTAssertEqual(queryCount(restingHeartRate.uniqueID), 1)
    }

    func testEnablingAnAdditionalMetricReportsIt() throws {
        let heartRate = try XCTUnwrap(HealthKitMetric.metric(uniqueID: "health_heart_rate"))
        _ = try generateSensors()
        stubbedValues[heartRate.uniqueID] = 71.6
        Current.sensors.setEnabledForAllServers(true, forUniqueID: heartRate.uniqueID)

        let sensors = try generateSensors()

        XCTAssertEqual(sensor(heartRate, in: sensors)?.State as? Int, 72)
        XCTAssertEqual(queryCount(heartRate.uniqueID), 1)
    }

    func testMetricsUseTheirOwnQueryWindow() throws {
        let bodyMass = try XCTUnwrap(HealthKitMetric.metric(uniqueID: "health_body_mass"))
        Current.sensors.setEnabledForAllServers(true, forUniqueID: bodyMass.uniqueID)
        Current.healthKitService.queryValue = { [weak self] metric, start, end in
            self?.recordWindow(start: start, end: end, for: metric.uniqueID)
            return nil
        }

        _ = try generateSensors()

        let now = Date(timeIntervalSince1970: 1_000_000)
        let calendar = Calendar(identifier: .gregorian)
        let energyWindow = try XCTUnwrap(window(activeEnergy.uniqueID))
        XCTAssertEqual(energyWindow.start, calendar.startOfDay(for: now))
        XCTAssertEqual(energyWindow.end, now)

        let bodyMassWindow = try XCTUnwrap(window(bodyMass.uniqueID))
        XCTAssertEqual(bodyMassWindow.start, calendar.date(byAdding: .day, value: -365, to: now))
    }

    func testSleepMetricsQueryWholeSleepDays() throws {
        let sleepDuration = try XCTUnwrap(HealthKitMetric.metric(uniqueID: "health_sleep_duration"))
        Current.sensors.setEnabledForAllServers(true, forUniqueID: sleepDuration.uniqueID)
        Current.healthKitService.queryValue = { [weak self] metric, start, end in
            self?.recordWindow(start: start, end: end, for: metric.uniqueID)
            return nil
        }

        _ = try generateSensors()

        let now = Date(timeIntervalSince1970: 1_000_000)
        let calendar = Calendar(identifier: .gregorian)
        let sleepDay = HealthKitSleepSummary.sleepDayStart(containing: now, calendar: calendar)
        let sleepWindow = try XCTUnwrap(window(sleepDuration.uniqueID))
        XCTAssertEqual(
            sleepWindow.start,
            calendar.date(byAdding: .day, value: -sleepDuration.lookbackDays, to: sleepDay)
        )
        XCTAssertEqual(sleepWindow.end, now)
    }

    func testEnablingASecondRingMetricObservesItDespiteTheSharedIdentifier() throws {
        // Every ring metric reads the one activity summary type, but each is observed through sample
        // types of its own, so the observation has to follow the enabled metrics, not their identifier.
        let move = try XCTUnwrap(HealthKitMetric.metric(uniqueID: "health_active_energy_burned_goal"))
        let stand = try XCTUnwrap(HealthKitMetric.metric(uniqueID: "health_apple_stand_hours"))
        XCTAssertEqual(move.identifier, stand.identifier)

        var observed = expectation(description: "move goal observed")
        Current.healthKitService.setObservedMetrics = { [weak self] metrics, _ in
            self?.recordObservation(of: metrics)
            observed.fulfill()
        }
        Current.sensors.setEnabledForAllServers(true, forUniqueID: move.uniqueID)
        _ = try generateSensors()
        wait(for: [observed], timeout: 5)
        XCTAssertTrue(observedMetricIDs().contains(move.uniqueID))
        XCTAssertFalse(observedMetricIDs().contains(stand.uniqueID))

        observed = expectation(description: "stand hours observed too")
        Current.sensors.setEnabledForAllServers(true, forUniqueID: stand.uniqueID)
        _ = try generateSensors()

        wait(for: [observed], timeout: 5)
        XCTAssertTrue(observedMetricIDs().contains(move.uniqueID))
        XCTAssertTrue(observedMetricIDs().contains(stand.uniqueID))
    }

    func testGoalsLookBackForTheLatestSummaryWhileProgressReadsToday() throws {
        let standHours = try XCTUnwrap(HealthKitMetric.metric(uniqueID: "health_apple_stand_hours"))
        let standGoal = try XCTUnwrap(HealthKitMetric.metric(uniqueID: "health_apple_stand_hours_goal"))
        Current.sensors.setEnabledForAllServers(true, forUniqueIDs: [standHours.uniqueID, standGoal.uniqueID])
        Current.healthKitService.queryValue = { [weak self] metric, start, end in
            self?.recordWindow(start: start, end: end, for: metric.uniqueID)
            return nil
        }

        _ = try generateSensors()

        let now = Date(timeIntervalSince1970: 1_000_000)
        let calendar = Calendar(identifier: .gregorian)
        let today = calendar.startOfDay(for: now)

        let hoursWindow = try XCTUnwrap(window(standHours.uniqueID))
        XCTAssertEqual(hoursWindow.start, today)
        XCTAssertEqual(hoursWindow.end, now)

        // A goal survives the gap between midnight and the day's first sample by carrying the latest
        // summary over.
        let goalWindow = try XCTUnwrap(window(standGoal.uniqueID))
        XCTAssertEqual(goalWindow.start, calendar.date(byAdding: .day, value: -standGoal.lookbackDays, to: today))
        XCTAssertEqual(goalWindow.end, now)
    }

    func testStandHoursAndGoalAreReportedAsWholeNumbers() throws {
        let stand = try XCTUnwrap(HealthKitMetric.metric(uniqueID: "health_apple_stand_hours"))
        let standGoal = try XCTUnwrap(HealthKitMetric.metric(uniqueID: "health_apple_stand_hours_goal"))
        Current.sensors.setEnabledForAllServers(true, forUniqueIDs: [stand.uniqueID, standGoal.uniqueID])
        stubbedValues[stand.uniqueID] = 7.6
        stubbedValues[standGoal.uniqueID] = 11.4

        let sensors = try generateSensors()

        let standSensor = try XCTUnwrap(sensor(stand, in: sensors))
        XCTAssertEqual(standSensor.Name, "Stand Hours")
        XCTAssertEqual(standSensor.Icon, "mdi:human-handsup")
        XCTAssertEqual(standSensor.UnitOfMeasurement, "hours")
        XCTAssertEqual(standSensor.State as? Int, 8)

        let goalSensor = try XCTUnwrap(sensor(standGoal, in: sensors))
        XCTAssertEqual(goalSensor.Name, "Stand Goal")
        XCTAssertEqual(goalSensor.UnitOfMeasurement, "hours")
        XCTAssertEqual(goalSensor.State as? Int, 11)
    }

    func testSleepMinutesAreReportedAsWholeMinutes() throws {
        let deepSleep = try XCTUnwrap(HealthKitMetric.metric(uniqueID: "health_sleep_deep"))
        Current.sensors.setEnabledForAllServers(true, forUniqueID: deepSleep.uniqueID)
        stubbedValues[deepSleep.uniqueID] = 61.4

        let sensors = try generateSensors()

        let deepSleepSensor = try XCTUnwrap(sensor(deepSleep, in: sensors))
        XCTAssertEqual(deepSleepSensor.Name, "Deep Sleep")
        XCTAssertEqual(deepSleepSensor.UnitOfMeasurement, "min")
        XCTAssertEqual(deepSleepSensor.State as? Int, 61)
    }

    func testLiveStepsAloneDoesNotQueryOrReportHistory() throws {
        Current.sensors.setEnabledForAllServers(true, forUniqueID: HealthKitMetric.steps.uniqueID)
        stubbedValues[HealthKitMetric.steps.uniqueID] = 800

        let sensors = try generateSensors()

        XCTAssertEqual(sensor(.steps, in: sensors)?.State as? Int, 800)
        XCTAssertNil(sensor(.stepsHistory, in: sensors))
        XCTAssertEqual(queryCount(HealthKitMetric.stepsHistory.uniqueID), 0)
    }

    func testHistoryUsesSevenCompletedLocalDaysAcrossDaylightSaving() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try XCTUnwrap(TimeZone(identifier: "America/New_York"))
        let now = try XCTUnwrap(calendar.date(from: DateComponents(year: 2026, month: 3, day: 10, hour: 12)))
        let today = calendar.startOfDay(for: now)
        let start = try XCTUnwrap(calendar.date(byAdding: .day, value: -7, to: today))
        let yesterday = try XCTUnwrap(calendar.date(byAdding: .day, value: -1, to: today))
        let priorDay = try XCTUnwrap(calendar.date(byAdding: .day, value: -2, to: today))
        let outOfRange = try XCTUnwrap(calendar.date(byAdding: .day, value: -1, to: start))
        Current.calendar = { calendar }
        Current.date = { now }
        Current.sensors.setEnabledForAllServers(true, forUniqueID: HealthKitMetric.stepsHistory.uniqueID)
        Current.healthKitService.queryDailySums = { [weak self] metric, start, end, _ in
            self?.recordQuery(metric.uniqueID)
            self?.recordWindow(start: start, end: end, for: metric.uniqueID)
            return [start: 0, priorDay: 2048.6, yesterday: 3200, today: 800, outOfRange: 111]
        }

        let sensors = try generateSensors()
        let history = try XCTUnwrap(sensor(.stepsHistory, in: sensors))
        let queried = try XCTUnwrap(window(HealthKitMetric.stepsHistory.uniqueID))

        XCTAssertEqual(queried.start, start)
        XCTAssertEqual(queried.end, today)
        XCTAssertEqual(queried.end.timeIntervalSince(queried.start), 167 * 3600)
        XCTAssertEqual(history.State as? Int, 3200)
        XCTAssertEqual(history.Attributes?["date"] as? String, "2026-03-09")
        XCTAssertEqual(
            history.Attributes?["daily_totals"] as? [String: Int],
            ["2026-03-03": 0, "2026-03-08": 2049, "2026-03-09": 3200]
        )
        XCTAssertNil(sensor(.steps, in: sensors))
        XCTAssertEqual(queryCount(HealthKitMetric.stepsHistory.uniqueID), 1)
        let json = history.toJSON()
        XCTAssertTrue(JSONSerialization.isValidJSONObject(json))
        let attributes = try XCTUnwrap(json["attributes"] as? [String: Any])
        XCTAssertEqual(
            attributes["daily_totals"] as? [String: Int],
            history.Attributes?["daily_totals"] as? [String: Int]
        )
    }

    func testMissingYesterdayKeepsEarlierDaysAndLateSamplesRepairTheHistory() throws {
        let calendar = Current.calendar()
        let today = calendar.startOfDay(for: Current.date())
        let previous = try XCTUnwrap(calendar.date(byAdding: .day, value: -2, to: today))
        let yesterday = try XCTUnwrap(calendar.date(byAdding: .day, value: -1, to: today))
        Current.sensors.setEnabledForAllServers(true, forUniqueID: HealthKitMetric.stepsHistory.uniqueID)
        Current.healthKitService.queryDailySums = { _, _, _, _ in [previous: 1234] }

        let first = try XCTUnwrap(sensor(.stepsHistory, in: generateSensors()))
        XCTAssertEqual(first.State as? String, "unavailable")
        XCTAssertEqual((first.Attributes?["daily_totals"] as? [String: Int])?.count, 1)
        let date = try XCTUnwrap(first.Attributes?["date"] as? String)

        Current.healthKitService.queryDailySums = { _, _, _, _ in [previous: 1400, yesterday: 3200] }
        let second = try XCTUnwrap(sensor(.stepsHistory, in: generateSensors()))
        let totals = try XCTUnwrap(second.Attributes?["daily_totals"] as? [String: Int])
        XCTAssertEqual(second.State as? Int, 3200)
        XCTAssertEqual(totals[date], 3200)
        XCTAssertEqual(Set(totals.values), [1400, 3200])
    }

    func testFailedHistoryReadIsOmittedAndDisablingClearsTheHistory() throws {
        Current.sensors.setEnabledForAllServers(true, forUniqueID: HealthKitMetric.stepsHistory.uniqueID)
        let first = try XCTUnwrap(sensor(.stepsHistory, in: generateSensors()))
        XCTAssertEqual(first.State as? String, "unavailable")
        XCTAssertEqual(first.Attributes?["daily_totals"] as? [String: Int], [:])

        Current.healthKitService.queryDailySums = { _, _, _, _ in
            throw HealthKitService.HealthKitServiceError.unavailable
        }
        XCTAssertNil(try sensor(.stepsHistory, in: generateSensors()))

        request.reason = .registration
        let unavailable = try XCTUnwrap(sensor(.stepsHistory, in: generateSensors()))
        XCTAssertEqual(unavailable.State as? String, "unavailable")

        Current.sensors.setEnabledForAllServers(false, forUniqueID: HealthKitMetric.stepsHistory.uniqueID)
        request.reason = .trigger("unit-test")
        Current.healthKitService.queryDailySums = { _, _, _, _ in
            XCTFail("Disabled history must not query HealthKit")
            return [:]
        }
        let disabled = try XCTUnwrap(sensor(.stepsHistory, in: generateSensors()))
        XCTAssertEqual(disabled.State as? String, "unavailable")
        XCTAssertEqual(disabled.Attributes?["daily_totals"] as? [String: Int], [:])
        XCTAssertNil(disabled.Attributes?["date"])
    }

    func testHistoryOnlyReachesTheServerThatEnabledIt() throws {
        let servers = FakeServerManager()
        let optedIn = servers.addFake()
        let other = servers.addFake()
        Current.servers = servers
        Current.sensors.register(provider: HealthKitSensor.self)
        Current.sensors.setEnabled(true, forUniqueID: HealthKitMetric.stepsHistory.uniqueID, on: optedIn)

        let calendar = Current.calendar()
        let today = calendar.startOfDay(for: Current.date())
        let yesterday = try XCTUnwrap(calendar.date(byAdding: .day, value: -1, to: today))
        Current.healthKitService.queryDailySums = { _, _, _, _ in [yesterday: 3200] }

        let allowed = try hang(Promise(Current.sensors.sensors(reason: .registration, server: optedIn)))
        let denied = try hang(Promise(Current.sensors.sensors(reason: .registration, server: other)))
        let allowedHistory = try XCTUnwrap(sensor(.stepsHistory, in: allowed.sensors))
        let deniedHistory = try XCTUnwrap(sensor(.stepsHistory, in: denied.sensors))
        XCTAssertEqual(allowedHistory.State as? Int, 3200)
        XCTAssertEqual(allowedHistory.Disabled, false)
        XCTAssertEqual((allowedHistory.Attributes?["daily_totals"] as? [String: Int])?.count, 1)
        XCTAssertEqual(deniedHistory.State as? String, "unavailable")
        XCTAssertNil(deniedHistory.Attributes)
        XCTAssertEqual(deniedHistory.Disabled, true)
    }

    func testIsHealthSensorMatchesEveryCatalogEntry() {
        for metric in HealthKitMetric.all {
            XCTAssertTrue(HealthKitSensor.isHealthSensor(uniqueID: metric.uniqueID), metric.uniqueID)
        }
        XCTAssertFalse(HealthKitSensor.isHealthSensor(uniqueID: "activity"))
        XCTAssertFalse(HealthKitSensor.isHealthSensor(uniqueID: nil))
    }
}
