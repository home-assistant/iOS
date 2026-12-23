import Foundation
import HADashboardKit
import HAKit
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import Testing

/// What a dashboard reads from its server and does on it, through each request's App Intent: what
/// is sent, how the reply is read, and what a failure turns into.
///
/// `.isolatedEnvironment`: the server, its API and the feedback generator are installed per test.
@Suite(.isolatedEnvironment)
@MainActor
struct DashboardServerClientTests {
    // MARK: - Actions

    @Test func aTapPerformsTheEntitysMainAction() async throws {
        let stub = DashboardTestServer.install(replies: ["call_service": [:]])
        stub.client.toggle(entityId: "light.desk", state: "on")
        await #expect(waitUntil { stub.sentData(named: "call_service") != nil })
        let sent = try #require(stub.sentData(named: "call_service"))
        #expect(sent["domain"] as? String == "light")
        #expect(sent["service"] as? String == "turn_off")
        #expect((sent["service_data"] as? [String: Any])?["entity_id"] as? String == "light.desk")
    }

    @Test func aTapThatFailedIsFelt() async {
        _ = DashboardTestServer.install()
        let haptics = SpyImpactFeedbackGenerator()
        Current.impactFeedback = haptics
        DashboardServerClient(server: Current.servers.all[0]).toggle(entityId: "light.desk", state: "on")
        await #expect(waitUntil { haptics.feedbacks == [.notification(.error)] })
    }

    @Test func aCardsActionIsPerformedWithItsTargetAndData() async throws {
        let stub = DashboardTestServer.install(replies: ["call_service": [:]])
        stub.client.perform(HADashboardServiceCall(
            domain: "light",
            service: "turn_on",
            target: ["entity_id": "light.desk"],
            data: ["brightness": 20]
        ))
        await #expect(waitUntil { stub.sentData(named: "call_service") != nil })
        let sent = try #require(stub.sentData(named: "call_service"))
        #expect(sent["service"] as? String == "turn_on")
        let serviceData = try #require(sent["service_data"] as? [String: Any])
        #expect(serviceData["entity_id"] as? String == "light.desk")
        #expect(serviceData["brightness"] as? Double == 20)
    }

    @Test func aCardsActionThatFailedIsFelt() async {
        let stub = DashboardTestServer.install()
        let haptics = SpyImpactFeedbackGenerator()
        Current.impactFeedback = haptics
        stub.client.perform(HADashboardServiceCall(domain: "script", service: "missing"))
        await #expect(waitUntil { haptics.feedbacks == [.notification(.error)] })
    }

    // MARK: - History

    @Test func anEntitysStatesComeBackOldestFirstFromTheStartOfThePeriod() async throws {
        let now = Date().timeIntervalSince1970
        let stub = DashboardTestServer.install(replies: [
            "history/history_during_period": [
                "light.desk": [
                    ["s": "off", "lu": 1000],
                    ["s": "on", "lu": now - 60],
                    ["lu": now - 30],
                ],
            ],
        ])
        let points = await stub.client.stateHistory(of: "light.desk", hours: 2)
        #expect(points.map(\.state) == ["off", "on"])
        // The state the period opened in began before it, and is drawn from its start.
        let first = try #require(points.first)
        #expect(first.date.timeIntervalSince1970 > now - 2 * 3600 - 60)
        let sent = try #require(stub.sentData(.history))
        #expect(sent["entity_ids"] as? [String] == ["light.desk"])
        #expect(sent["minimal_response"] as? Bool == true)
        #expect(sent["start_time"] is String)
    }

    @Test func aLongHistoryIsThinnedToWhatACardCanDraw() async {
        let entries = (0 ..< 200).map { ["s": "\($0)", "lu": 1000 + Double($0)] as [String: Any] }
        let stub = DashboardTestServer.install(replies: [
            "history/history_during_period": ["sensor.power": entries + [["s": "unavailable", "lu": 2000]]],
        ])
        let numbers = await stub.client.history(of: "sensor.power", hours: 24)
        #expect(numbers.count == 96)
        #expect(numbers.first == 0)
        #expect(numbers.last.map { $0 > 190 } == true)
    }

    @Test func aShortHistoryIsKeptWhole() async {
        let stub = DashboardTestServer.install(replies: [
            "history/history_during_period": ["sensor.power": [["s": "1", "lu": 1], ["s": "x", "lu": 2],
                                                               ["s": "2.5", "lu": 3]]],
        ])
        await #expect(stub.client.history(of: "sensor.power", hours: 0) == [1, 2.5])
    }

    @Test func aStretchOfHistoryIsReadByEntity() async throws {
        let interval = DateInterval(start: Date(timeIntervalSince1970: 10000), duration: 3600)
        let stub = DashboardTestServer.install(replies: [
            "history/history_during_period": [
                "light.a": [["s": "on", "lu": 5000], ["s": "off", "lu": 12000], ["lu": 13000]],
                "light.b": [],
            ],
        ])
        let history = try await #require(stub.client.stateHistory(of: ["light.a", "light.b"], in: interval))
        #expect(history["light.a"] == [
            DashboardHistoryPoint(date: interval.start, state: "on"),
            DashboardHistoryPoint(date: Date(timeIntervalSince1970: 12000), state: "off"),
        ])
        #expect(history["light.b"] == [])
        let sent = try #require(stub.sentData(.history))
        #expect(sent["entity_ids"] as? [String] == ["light.a", "light.b"])
        #expect(sent["end_time"] is String)
    }

    @Test func aStretchOfHistoryOfNothingIsNotAsked() async {
        let stub = DashboardTestServer.install()
        let history = await stub.client.stateHistory(of: [], in: DateInterval(start: Date(), duration: 60))
        #expect(history?.isEmpty == true)
        #expect(stub.sentCommands.isEmpty)
    }

    @Test func aStretchOfHistoryTheServerRefusedIsNil() async {
        let stub = DashboardTestServer.install()
        await #expect(stub.client.stateHistory(of: ["light.a"], in: DateInterval(start: Date(), duration: 60)) == nil)
    }

    // MARK: - Statistics

    @Test func statisticsAreOnlyReadForAnEntityThatKeepsThem() async throws {
        let stub = DashboardTestServer.install(replies: [
            "recorder/get_statistics_metadata": [["statistic_id": "sensor.temperature"]],
            "recorder/statistics_during_period": [
                "sensor.temperature": [["start": 0, "end": 300_000, "mean": 20.5], ["mean": 1]],
            ],
        ])
        let points = try await #require(stub.client.statistics(of: "sensor.temperature", hours: 3))
        #expect(points == [DashboardStatisticsPoint(
            start: Date(timeIntervalSince1970: 0),
            end: Date(timeIntervalSince1970: 300),
            mean: 20.5
        )])
        let sent = try #require(stub.sentData(.statistics))
        #expect(sent["statistic_ids"] as? [String] == ["sensor.temperature"])
        #expect(sent["period"] as? String == "5minute")
        #expect(sent["types"] as? [String] == ["state", "min", "mean", "max"])
    }

    @Test func anEntityWithoutStatisticsHasNone() async {
        let stub = DashboardTestServer.install(replies: ["recorder/get_statistics_metadata": []])
        await #expect(stub.client.statistics(of: "sensor.temperature", hours: 3) == nil)
        #expect(!stub.sentCommands.contains(DashboardServerCommand.statistics.rawValue))
    }

    @Test func statisticsMetadataIsReadByStatistic() async throws {
        let stub = DashboardTestServer.install(replies: [
            "recorder/get_statistics_metadata": [
                ["statistic_id": "sensor.energy", "name": "Energy", "statistics_unit_of_measurement": "kWh"],
            ],
        ])
        let metadata = await stub.client.statisticsMetadata(of: ["sensor.energy"])
        #expect(metadata["sensor.energy"]?.name == "Energy")
        #expect(metadata["sensor.energy"]?.unit == "kWh")
        try #expect(#require(stub.sentData(.statisticsMetadata))["statistic_ids"] as? [String] == ["sensor.energy"])
    }

    @Test func statisticsMetadataOfNothingIsNotAsked() async {
        let stub = DashboardTestServer.install()
        await #expect(stub.client.statisticsMetadata(of: []).isEmpty)
        #expect(stub.sentCommands.isEmpty)
    }

    // MARK: - Energy

    @Test func energyChangesAreAskedInKilowattHours() async throws {
        let interval = DateInterval(start: Date(timeIntervalSince1970: 0), duration: 86400)
        let stub = DashboardTestServer.install(replies: [
            "recorder/statistics_during_period": ["sensor.grid": [["start": 3_600_000, "change": 1.5]]],
        ])
        let changes = await stub.client.energyChanges(of: ["sensor.grid"], in: interval, period: "hour")
        #expect(changes == EnergyChanges(byStatistic: [
            "sensor.grid": [.init(start: Date(timeIntervalSince1970: 3600), value: 1.5)],
        ]))
        let sent = try #require(stub.sentData(.statistics))
        #expect(sent["period"] as? String == "hour")
        #expect(sent["types"] as? [String] == ["change"])
        #expect(sent["units"] as? [String: String] == ["energy": "kWh"])
        #expect(sent["statistic_ids"] as? [String] == ["sensor.grid"])
    }

    @Test func energyChangesOfNothingAreNone() async {
        let stub = DashboardTestServer.install()
        let changes = await stub.client.energyChanges(of: [], in: DateInterval(), period: "day")
        #expect(changes == EnergyChanges(byStatistic: [:]))
        #expect(stub.sentCommands.isEmpty)
    }

    @Test func energyChangesTheServerRefusedAreNil() async {
        let stub = DashboardTestServer.install()
        await #expect(stub.client.energyChanges(of: ["sensor.grid"], in: DateInterval(), period: "day") == nil)
    }

    @Test func theCostSensorsAreReadByTheStatisticTheyPrice() async {
        let stub = DashboardTestServer.install(replies: [
            "energy/info": ["cost_sensors": ["sensor.grid": "sensor.grid_cost", "sensor.none": NSNull()]],
        ])
        await #expect(stub.client.energyCostSensors() == ["sensor.grid": "sensor.grid_cost"])
    }

    @Test func noCostSensorsWhenTheServerDidNotAnswer() async {
        let stub = DashboardTestServer.install()
        await #expect(stub.client.energyCostSensors().isEmpty)
    }

    // MARK: - Logbook

    @Test func theLogbookComesBackNewestFirst() async throws {
        let stub = DashboardTestServer.install(replies: ["logbook/get_events": [["when": 1], ["when": 2]]])
        let entries = await stub.client.logbook(of: ["light.a"], hours: 24)
        #expect(entries.map { $0["when"]?.doubleValue } == [2, 1])
        try #expect(#require(stub.sentData(.logbook))["entity_ids"] as? [String] == ["light.a"])
    }

    @Test func theLogbookOfNothingIsEmpty() async {
        let stub = DashboardTestServer.install()
        await #expect(stub.client.logbook(of: [], hours: 24).isEmpty)
        #expect(stub.sentCommands.isEmpty)
    }

    @Test func aStretchOfTheLogbookNamesItsEntitiesAndContext() async throws {
        let stub = DashboardTestServer.install(replies: ["logbook/get_events": [["when": 1], ["when": 2]]])
        let interval = DateInterval(start: Date(timeIntervalSince1970: 0), duration: 60)
        let entries = try await #require(stub.client.logbook(of: ["light.a"], in: interval, contextId: "ctx"))
        #expect(entries.map { $0["when"]?.doubleValue } == [2, 1])
        let sent = try #require(stub.sentData(.logbook))
        #expect(sent["entity_ids"] as? [String] == ["light.a"])
        #expect(sent["context_id"] as? String == "ctx")
        #expect(sent["end_time"] is String)
    }

    @Test func aStretchOfTheWholeHomesLogbookNamesNoEntity() async throws {
        let stub = DashboardTestServer.install(replies: ["logbook/get_events": []])
        let entries = await stub.client.logbook(of: [], in: DateInterval(start: Date(), duration: 60))
        #expect(entries?.isEmpty == true)
        let sent = try #require(stub.sentData(.logbook))
        #expect(sent["entity_ids"] == nil)
        #expect(sent["context_id"] == nil)
    }

    @Test func aStretchOfTheLogbookTheServerRefusedIsNil() async {
        let stub = DashboardTestServer.install()
        await #expect(stub.client.logbook(of: ["light.a"], in: DateInterval(start: Date(), duration: 60)) == nil)
    }

    // MARK: - An entity's own screens

    @Test func anEntitysOwnScreensReadWhatTheyShow() async throws {
        let stub = DashboardTestServer.install(replies: [
            "search/related": ["device": ["abc"]],
            "config/entity_registry/get": ["entity_id": "light.a", "name": "Desk"],
            "sensor/device_class_convertible_units": ["units": ["W", "kW"]],
            "number/device_class_convertible_units": ["units": ["°C"]],
            "config/entity_registry/get_automatic_entity_ids": ["light.a": "light.desk_lamp"],
            "script/config": ["config": ["description": "Wakes the house"]],
        ])
        let client = stub.client
        await #expect(client.relatedItems(of: "light.a") == ["device": ["abc"]])
        try #expect(#require(stub.sentData(.related))["item_id"] as? String == "light.a")
        await #expect(client.entitySettings(of: "light.a")?["name"] == "Desk")
        await #expect(client.convertibleUnits(for: .sensor, deviceClass: "power") == ["W", "kW"])
        try #expect(#require(stub.sentData(.sensorConvertibleUnits))["device_class"] as? String == "power")
        await #expect(client.convertibleUnits(for: .number, deviceClass: "temperature") == ["°C"])
        await #expect(client.automaticEntityId(of: "light.a") == "light.desk_lamp")
        await #expect(client.scriptConfiguration(of: "script.wake") == ["description": "Wakes the house"])
        try #expect(#require(stub.sentData(.scriptConfiguration))["entity_id"] as? String == "script.wake")
    }

    @Test func anEntitysOwnScreensShowNothingTheServerRefused() async {
        let stub = DashboardTestServer.install()
        let client = stub.client
        await #expect(client.relatedItems(of: "light.a") == nil)
        await #expect(client.entitySettings(of: "light.a") == nil)
        await #expect(client.convertibleUnits(for: .sensor, deviceClass: "power").isEmpty)
        await #expect(client.automaticEntityId(of: "light.a") == nil)
        await #expect(client.scriptConfiguration(of: "script.wake") == nil)
    }

    // MARK: - Changes

    @Test func changesTheServerTookSayNothing() async throws {
        let stub = DashboardTestServer.install(replies: [
            "config/entity_registry/update": ["entity_entry": [:]],
            "config/entity_registry/remove": [:],
            "repairs/ignore_issue": [:],
            "config_entries/ignore_flow": [:],
            "todo/item/move": [:],
        ])
        let client = stub.client
        await #expect(client.saveEntitySettings(of: "light.a", changes: ["name": "Desk"]) == nil)
        let update = try #require(stub.sentData(.updateEntityRegistryEntry))
        #expect(update["entity_id"] as? String == "light.a")
        #expect(update["name"] as? String == "Desk")
        await #expect(client.saveEntitySettings(
            of: "light.a",
            changes: ["options_domain": "light", "options": ["favorite_colors": [["color_temp_kelvin": 2700]]]]
        ) == nil)
        let favorites = try #require(stub.sentData(.updateEntityRegistryEntry))
        #expect(favorites["options_domain"] as? String == "light")
        let options = try #require(favorites["options"] as? [String: [[String: Int]]])
        #expect(options == ["favorite_colors": [["color_temp_kelvin": 2700]]])
        await #expect(client.removeEntity("light.a") == nil)
        try #expect(#require(stub.sentData(.removeEntityRegistryEntry))["entity_id"] as? String == "light.a")
        await #expect(client.ignoreRepairsIssue(domain: "hue", issueId: "old", ignore: true) == nil)
        let ignore = try #require(stub.sentData(.ignoreRepairsIssue))
        #expect(ignore["domain"] as? String == "hue")
        #expect(ignore["issue_id"] as? String == "old")
        #expect(ignore["ignore"] as? Bool == true)
        await #expect(client.ignoreConfigFlow("flow1", title: "Bulb") == nil)
        let flow = try #require(stub.sentData(.ignoreConfigFlow))
        #expect(flow["flow_id"] as? String == "flow1")
        #expect(flow["title"] as? String == "Bulb")
        await #expect(client.moveTodoItem(entityId: "todo.list", uid: "b", previousUid: "a") == nil)
        let move = try #require(stub.sentData(.moveTodoItem))
        #expect(move["uid"] as? String == "b")
        #expect(move["previous_uid"] as? String == "a")
        await #expect(client.moveTodoItem(entityId: "todo.list", uid: "b", previousUid: nil) == nil)
        try #expect(#require(stub.sentData(.moveTodoItem))["previous_uid"] == nil)
    }

    @Test func changesTheServerRefusedSayWhatWentWrong() async {
        let stub = DashboardTestServer.install()
        let client = stub.client
        await #expect(client.saveEntitySettings(of: "light.a", changes: ["name": "Desk"]) != nil)
        await #expect(client.removeEntity("light.a") != nil)
        await #expect(client.ignoreRepairsIssue(domain: "hue", issueId: "old", ignore: false) != nil)
        await #expect(client.ignoreConfigFlow("flow1", title: "Bulb") != nil)
        await #expect(client.moveTodoItem(entityId: "todo.list", uid: "b", previousUid: nil) != nil)
    }

    @Test func settingsThatAreNotJSONAreNotSent() async {
        let stub = DashboardTestServer.install()
        let error = await stub.client.saveEntitySettings(of: "light.a", changes: ["precision": .number(.nan)])
        #expect(error == L10n.AppIntents.Error.invalidResponse)
        #expect(stub.sentCommands.isEmpty)
    }

    @Test(arguments: [
        (
            CalendarEventAction.create(entityId: "calendar.home", event: ["summary": "Dentist"]),
            DashboardServerCommand.createCalendarEvent
        ),
        (
            .update(entityId: "calendar.home", uid: "1", recurrenceId: nil, range: nil, event: ["summary": "Dentist"]),
            .updateCalendarEvent
        ),
        (.delete(entityId: "calendar.home", uid: "1", recurrenceId: nil, range: nil), .deleteCalendarEvent),
    ])
    func aCalendarEventIsChangedByItsOwnCommand(
        action: CalendarEventAction,
        command: DashboardServerCommand
    ) async throws {
        let stub = DashboardTestServer.install(replies: [command.rawValue: [:]])
        await #expect(stub.client.changeCalendarEvent(action) == nil)
        try #expect(#require(stub.sentData(command))["entity_id"] as? String == "calendar.home")
    }

    @Test func aCalendarEventTheServerRefusedSaysWhatWentWrong() async {
        let stub = DashboardTestServer.install()
        await #expect(stub.client.changeCalendarEvent(.create(entityId: "calendar.home", event: [:])) != nil)
    }

    // MARK: - Helpers

    /// Lets the main actor run until `condition` holds, for at most about 30 seconds.
    private func waitUntil(_ condition: () -> Bool) async -> Bool {
        for _ in 0 ..< 3000 {
            if condition() {
                return true
            }
            try? await Task.sleep(for: .milliseconds(10))
        }
        return condition()
    }
}
