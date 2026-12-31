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
        HealthKitSensor.resetRuntimeStateForTesting()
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
        HealthKitSensor.resetRuntimeStateForTesting()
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

    private func stopFailingReads(of uniqueID: String) {
        lock.lock()
        defer { lock.unlock() }
        failingMetricIDs.remove(uniqueID)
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
        HealthKitSensor.resetRuntimeStateForTesting()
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

    func testTotalIncreasingMetricsDoNotDecreaseWithinTheSameDay() throws {
        let steps = HealthKitMetric.steps
        let distance = try XCTUnwrap(HealthKitMetric.metric(uniqueID: "health_distance_walking_running"))
        Current.sensors.setEnabledForAllServers(true, forUniqueIDs: [steps.uniqueID, distance.uniqueID])

        let startOfDay = Current.calendar().startOfDay(for: Current.date())
        Current.date = { startOfDay.addingTimeInterval(11 * 3600 + 22 * 60 + 41) }
        stubbedValues[steps.uniqueID] = 1468
        stubbedValues[distance.uniqueID] = 1.10
        let first = try generateSensors()
        XCTAssertEqual(sensor(steps, in: first)?.State as? Int, 1468)
        XCTAssertEqual(sensor(distance, in: first)?.State as? Double, 1.10)

        // HealthKit reconciles sources and returns lower values moments later on the same day.
        Current.date = { startOfDay.addingTimeInterval(11 * 3600 + 22 * 60 + 45) }
        stubbedValues[steps.uniqueID] = 1066
        stubbedValues[distance.uniqueID] = 0.83
        let afterDrop = try generateSensors()
        XCTAssertEqual(sensor(steps, in: afterDrop)?.State as? Int, 1468)
        XCTAssertEqual(sensor(distance, in: afterDrop)?.State as? Double, 1.10)

        // Once today's total surpasses the previous high, it advances normally.
        Current.date = { startOfDay.addingTimeInterval(11 * 3600 + 32 * 60 + 41) }
        stubbedValues[steps.uniqueID] = 1520
        stubbedValues[distance.uniqueID] = 1.25
        let afterIncrease = try generateSensors()
        XCTAssertEqual(sensor(steps, in: afterIncrease)?.State as? Int, 1520)
        XCTAssertEqual(sensor(distance, in: afterIncrease)?.State as? Double, 1.25)
    }

    func testTotalIncreasingMetricsResetOnANewCalendarDay() throws {
        let steps = HealthKitMetric.steps
        Current.sensors.setEnabledForAllServers(true, forUniqueID: steps.uniqueID)

        stubbedValues[steps.uniqueID] = 3300
        let dayOne = try generateSensors()
        XCTAssertEqual(sensor(steps, in: dayOne)?.State as? Int, 3300)

        let nextDay = try XCTUnwrap(Current.calendar().date(byAdding: .day, value: 1, to: Current.date()))
        Current.date = { nextDay }
        stubbedValues[steps.uniqueID] = 50
        let dayTwo = try generateSensors()
        XCTAssertEqual(sensor(steps, in: dayTwo)?.State as? Int, 50)
    }

    func testOverlappingPreMidnightUpdatePreservesNewerDayTotalsInReplacementPayload() throws {
        let steps = HealthKitMetric.steps
        Current.sensors.setEnabledForAllServers(true, forUniqueID: steps.uniqueID)

        let dayOne = Current.date()
        let dayTwo = try XCTUnwrap(Current.calendar().date(byAdding: .day, value: 1, to: dayOne))

        let preMidnightEntered = expectation(description: "pre-midnight-entered")
        let (preMidnightGate, releasePreMidnight) = AsyncStream.makeStream(of: Void.self)
        Current.healthKitService.queryValue = { [restingHeartRate] metric, _, end in
            if metric.uniqueID == steps.uniqueID, end == dayOne {
                preMidnightEntered.fulfill()
                for await _ in preMidnightGate {}
                return 3000
            }
            if metric.uniqueID == steps.uniqueID {
                return 500
            }
            return metric.uniqueID == restingHeartRate.uniqueID ? 60.0 : nil
        }

        Current.date = { dayOne }
        let preMidnightPromise = HealthKitSensor(request: request).sensors()
        wait(for: [preMidnightEntered], timeout: 5)

        // Post-midnight read finishes first with day two's 500 steps.
        Current.date = { dayTwo }
        let dayTwoSensors = try hang(HealthKitSensor(request: request).sensors())
        XCTAssertEqual(sensor(steps, in: dayTwoSensors)?.State as? Int, 500)

        // Pre-midnight read finishes late: it carries day two's stored value (500) instead of
        // regressing to 3000 while non-total metrics still report.
        releasePreMidnight.finish()
        let stale = try hang(preMidnightPromise)
        XCTAssertEqual(sensor(steps, in: stale)?.State as? Int, 500)
        XCTAssertEqual(sensor(restingHeartRate, in: stale)?.State as? Double, 60.0)
    }

    func testBackwardSystemClockCorrectionDoesNotFreezeTotalsOrSuppressMidnightReset() throws {
        let steps = HealthKitMetric.steps
        Current.sensors.setEnabledForAllServers(true, forUniqueID: steps.uniqueID)

        let dayOne = Current.date()
        let dayTwo = try XCTUnwrap(Current.calendar().date(byAdding: .day, value: 1, to: dayOne))

        // Clock was ahead (dayTwo) and persisted 3000 steps, then NTP adjusts clock back to dayOne.
        Current.date = { dayTwo }
        stubbedValues[steps.uniqueID] = 3000
        _ = try generateSensors()

        Current.date = { dayOne }
        stubbedValues[steps.uniqueID] = 400
        let afterClockStepBack = try generateSensors()
        XCTAssertEqual(sensor(steps, in: afterClockStepBack)?.State as? Int, 400)

        // Advances normally on the corrected clock and resets across midnight after relaunch.
        Current.date = { dayOne.addingTimeInterval(60) }
        stubbedValues[steps.uniqueID] = 550
        let advanced = try generateSensors()
        XCTAssertEqual(sensor(steps, in: advanced)?.State as? Int, 550)

        HealthKitSensor.resetRuntimeStateForTesting()
        Current.date = { dayTwo }
        stubbedValues[steps.uniqueID] = 25
        let afterRelaunchMidnight = try generateSensors()
        XCTAssertEqual(sensor(steps, in: afterRelaunchMidnight)?.State as? Int, 25)
    }

    func testStaleUpdatePreservesUnavailableAndRefusedReadsWithoutSubstitutingMaxima() throws {
        let steps = HealthKitMetric.steps
        Current.sensors.setEnabledForAllServers(true, forUniqueID: steps.uniqueID)

        let t0 = Current.date()
        let t1 = t0.addingTimeInterval(60)
        let t2 = t0.addingTimeInterval(120)

        // Case 1: Delayed registration read refused by HealthKit (nil) must stay unavailable even
        // after a newer read committed 1520.
        let refusedEntered = expectation(description: "refused-entered")
        let (refusedGate, releaseRefused) = AsyncStream.makeStream(of: Void.self)
        Current.healthKitService.queryValue = { metric, _, end in
            guard metric.uniqueID == steps.uniqueID else { return nil }
            if end == t0 {
                refusedEntered.fulfill()
                for await _ in refusedGate {}
                throw HealthKitService.HealthKitServiceError.unavailable
            }
            return end == t1 ? 1520 : nil
        }

        let registrationRequest = SensorProviderRequest(
            reason: .registration,
            dependencies: request.dependencies,
            location: nil,
            serverVersion: request.serverVersion
        )
        Current.date = { t0 }
        let refusedPromise = HealthKitSensor(request: registrationRequest).sensors()
        wait(for: [refusedEntered], timeout: 5)

        Current.date = { t1 }
        let committed = try hang(HealthKitSensor(request: request).sensors())
        XCTAssertEqual(sensor(steps, in: committed)?.State as? Int, 1520)

        releaseRefused.finish()
        let refusedResult = try hang(refusedPromise)
        XCTAssertEqual(sensor(steps, in: refusedResult)?.State as? String, "unavailable")

        // Case 2: Delayed numeric read finishing after a newer read reported unavailable must stay
        // unavailable rather than restoring historical maxima.
        let numericEntered = expectation(description: "numeric-entered")
        let (numericGate, releaseNumeric) = AsyncStream.makeStream(of: Void.self)
        Current.healthKitService.queryValue = { metric, _, end in
            guard metric.uniqueID == steps.uniqueID else { return nil }
            if end == t1 {
                numericEntered.fulfill()
                for await _ in numericGate {}
                return 1400
            }
            return nil
        }

        Current.date = { t1 }
        let staleNumericPromise = HealthKitSensor(request: request).sensors()
        wait(for: [numericEntered], timeout: 5)

        Current.date = { t2 }
        let unavailableLatest = try hang(HealthKitSensor(request: request).sensors())
        XCTAssertEqual(sensor(steps, in: unavailableLatest)?.State as? String, "unavailable")

        releaseNumeric.finish()
        let staleNumericResult = try hang(staleNumericPromise)
        XCTAssertEqual(sensor(steps, in: staleNumericResult)?.State as? String, "unavailable")

        // Case 3: After a relaunch (empty in-memory committed states) where a newer read is locked
        // (unreadable), a delayed older read falls back to the persisted same-day maximum.
        Current.date = { t2 }
        Current.healthKitService.queryValue = { metric, _, _ in
            metric.uniqueID == steps.uniqueID ? 1800 : nil
        }
        _ = try generateSensors()
        HealthKitSensor.resetRuntimeStateForTesting()

        let relaunchEntered = expectation(description: "relaunch-entered")
        let (relaunchGate, releaseRelaunch) = AsyncStream.makeStream(of: Void.self)
        Current.healthKitService.queryValue = { metric, _, end in
            guard metric.uniqueID == steps.uniqueID else { return nil }
            if end == t1 {
                relaunchEntered.fulfill()
                for await _ in relaunchGate {}
                return 1200
            }
            throw HealthKitService.HealthKitServiceError.unavailable
        }
        Current.date = { t1 }
        let relaunchStalePromise = HealthKitSensor(request: request).sensors()
        wait(for: [relaunchEntered], timeout: 5)

        Current.date = { t2 }
        _ = try hang(HealthKitSensor(request: request).sensors())
        releaseRelaunch.finish()
        let relaunchStaleResult = try hang(relaunchStalePromise)
        XCTAssertEqual(sensor(steps, in: relaunchStaleResult)?.State as? Int, 1800)
    }

    func testFixedCalendarSnapshotBindsQueryCalendarDuringHealthKitReads() throws {
        let steps = HealthKitMetric.steps
        Current.sensors.setEnabledForAllServers(true, forUniqueID: steps.uniqueID)

        let east = try XCTUnwrap(TimeZone(secondsFromGMT: 14 * 3600))
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = east
        Current.calendar = { calendar }

        var capturedQueryCalendar: Calendar?
        Current.healthKitService.queryValue = { [lock] metric, _, _ in
            guard metric.uniqueID == steps.uniqueID else { return nil }
            lock.lock()
            capturedQueryCalendar = HealthKitService.queryCalendar
            lock.unlock()
            return 800
        }

        _ = try generateSensors()
        XCTAssertEqual(capturedQueryCalendar?.timeZone.secondsFromGMT(), east.secondsFromGMT())

        let autoSnapshot = HealthKitService.fixedCalendarSnapshot(from: .autoupdatingCurrent, at: Current.date())
        XCTAssertEqual(autoSnapshot.identifier, Calendar.autoupdatingCurrent.identifier)
    }

    func testWestwardTimeZoneChangeAcrossMidnightReportsFreshDailyTotals() throws {
        let steps = HealthKitMetric.steps
        Current.sensors.setEnabledForAllServers(true, forUniqueID: steps.uniqueID)

        let eastTimeZone = try XCTUnwrap(TimeZone(secondsFromGMT: 14 * 3600))
        let westTimeZone = try XCTUnwrap(TimeZone(secondsFromGMT: -10 * 3600))
        var eastCalendar = Calendar(identifier: .gregorian)
        eastCalendar.timeZone = eastTimeZone
        var westCalendar = Calendar(identifier: .gregorian)
        westCalendar.timeZone = westTimeZone

        // 2026-01-13 01:00 UTC+14 (epoch t0) -> 2026-01-12 01:01 UTC-10 (epoch t0 + 60s).
        let t0 = Date(timeIntervalSince1970: 1_768_215_600)
        Current.calendar = { eastCalendar }
        Current.date = { t0 }
        stubbedValues[steps.uniqueID] = 3300
        let beforeTravel = try generateSensors()
        XCTAssertEqual(sensor(steps, in: beforeTravel)?.State as? Int, 3300)

        Current.calendar = { westCalendar }
        Current.date = { t0.addingTimeInterval(60) }
        stubbedValues[steps.uniqueID] = 50
        let afterTravel = try generateSensors()
        XCTAssertEqual(sensor(steps, in: afterTravel)?.State as? Int, 50)
    }

    func testOverlappingUpdatesNeverPublishDecreasingStepsOutOfOrder() throws {
        let steps = HealthKitMetric.steps
        Current.sensors.setEnabledForAllServers(true, forUniqueID: steps.uniqueID)

        let startOfDay = Current.calendar().startOfDay(for: Current.date())
        let earlierStart = startOfDay.addingTimeInterval(11 * 3600)
        let laterStart = startOfDay.addingTimeInterval(11 * 3600 + 5)

        let earlierEntered = expectation(description: "earlier-query-entered")
        let (earlierGate, releaseEarlier) = AsyncStream.makeStream(of: Void.self)
        Current.healthKitService.queryValue = { metric, _, end in
            guard metric.uniqueID == steps.uniqueID else { return nil }
            if end == earlierStart {
                earlierEntered.fulfill()
                for await _ in earlierGate {}
                return 1468
            }
            return 1520
        }

        Current.date = { earlierStart }
        let earlierPromise = HealthKitSensor(request: request).sensors()
        wait(for: [earlierEntered], timeout: 5)

        Current.date = { laterStart }
        let laterSensors = try hang(HealthKitSensor(request: request).sensors())
        XCTAssertEqual(sensor(steps, in: laterSensors)?.State as? Int, 1520)

        releaseEarlier.finish()
        let earlierSensors = try hang(earlierPromise)
        XCTAssertEqual(sensor(steps, in: earlierSensors)?.State as? Int, 1520)
    }

    func testSwitchingPreferredCalendarPreservesSameDayClamping() throws {
        let steps = HealthKitMetric.steps
        Current.sensors.setEnabledForAllServers(true, forUniqueID: steps.uniqueID)

        let timeZone = try XCTUnwrap(TimeZone(secondsFromGMT: 0))
        var japanese = Calendar(identifier: .japanese)
        japanese.timeZone = timeZone
        var gregorian = Calendar(identifier: .gregorian)
        gregorian.timeZone = timeZone

        let midday = gregorian.startOfDay(for: Current.date()).addingTimeInterval(12 * 3600)
        Current.calendar = { japanese }
        Current.date = { midday }
        stubbedValues[steps.uniqueID] = 1468
        let first = try generateSensors()
        XCTAssertEqual(sensor(steps, in: first)?.State as? Int, 1468)

        // Switching from Japanese to Gregorian on the same day must keep clamping instead of
        // treating the new era as an earlier day.
        Current.calendar = { gregorian }
        Current.date = { midday.addingTimeInterval(60) }
        stubbedValues[steps.uniqueID] = 1066
        let second = try generateSensors()
        XCTAssertEqual(sensor(steps, in: second)?.State as? Int, 1468)
    }

    func testMeasurementMetricsStillDecreaseWithinTheSameDay() throws {
        stubbedValues[restingHeartRate.uniqueID] = 62.4
        let first = try generateSensors()
        XCTAssertEqual(sensor(restingHeartRate, in: first)?.State as? Double, 62.4)

        Current.date = { Date(timeIntervalSince1970: 1_000_060) }
        stubbedValues[restingHeartRate.uniqueID] = 58.0
        let second = try generateSensors()
        XCTAssertEqual(sensor(restingHeartRate, in: second)?.State as? Double, 58.0)
    }

    func testMeasurementOnlyMetricsDoNotStoreDailyMaxima() throws {
        Current.sensors = SensorContainer()
        SensorEnablementStore.resetForTesting()
        HealthKitSensor.resetRuntimeStateForTesting()
        Current.settingsStore.prefs.removeObject(forKey: Self.reportedKey)
        Current.sensors.setEnabledForAllServers(true, forUniqueID: restingHeartRate.uniqueID)

        stubbedValues[restingHeartRate.uniqueID] = 62.4
        let first = try generateSensors()
        XCTAssertEqual(sensor(restingHeartRate, in: first)?.State as? Double, 62.4)

        stubbedValues[restingHeartRate.uniqueID] = 58.0
        let second = try generateSensors()
        XCTAssertEqual(sensor(restingHeartRate, in: second)?.State as? Double, 58.0)
        XCTAssertNil(Current.settingsStore.prefs.dictionary(forKey: "healthSensorsDailyMaxima"))
    }

    func testUnreadableReadPreservesSameDayHighWaterMark() throws {
        let steps = HealthKitMetric.steps
        Current.sensors.setEnabledForAllServers(true, forUniqueID: steps.uniqueID)

        stubbedValues[steps.uniqueID] = 1468
        _ = try generateSensors()

        // Device locks and HealthKit refuses reads; sensor is omitted without erasing the daily high.
        failReads(of: steps.uniqueID)
        let locked = try generateSensors()
        XCTAssertNil(sensor(steps, in: locked))

        // Device unlocks and HealthKit returns a lower reconciled value; high-water mark still holds.
        stopFailingReads(of: steps.uniqueID)
        stubbedValues[steps.uniqueID] = 1066
        let unlocked = try generateSensors()
        XCTAssertEqual(sensor(steps, in: unlocked)?.State as? Int, 1468)
    }

    func testIsHealthSensorMatchesEveryCatalogEntry() {
        for metric in HealthKitMetric.all {
            XCTAssertTrue(HealthKitSensor.isHealthSensor(uniqueID: metric.uniqueID), metric.uniqueID)
        }
        XCTAssertFalse(HealthKitSensor.isHealthSensor(uniqueID: "activity"))
        XCTAssertFalse(HealthKitSensor.isHealthSensor(uniqueID: nil))
    }
}
