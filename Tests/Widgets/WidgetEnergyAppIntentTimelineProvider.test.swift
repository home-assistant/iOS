@testable import HomeAssistant

import Foundation
import HAKit
@testable import Shared
import SharedTesting
import Testing
import WidgetKit

/// The energy widget's entries, built from the dashboard preferences, the statistics and the live
/// power readings a stub connection answers with.
///
/// `.isolatedEnvironment`: every request is answered synchronously on the test's own task, so the
/// servers, API cache and clock the test installs reach the provider without touching the globals.
@Suite(.isolatedEnvironment)
struct WidgetEnergyAppIntentTimelineProviderTests {
    @available(iOS 17, *)
    private var provider: WidgetEnergyAppIntentTimelineProvider { .init() }

    // MARK: - Gallery

    /// The gallery is served the sample day without a single request, and its headline figures are
    /// that day's own totals.
    @available(iOS 17, *)
    @Test func theGalleryShowsTheSampleDayWithoutAskingTheServer() async throws {
        let (server, connection) = install { _ in .failure(widgetStubUnexpected) }
        let context = WidgetTestTimelineContext(isPreview: true)

        let timeline = await provider.timeline(for: Self.configuration(server: server), in: context)
        let entry = try #require(timeline.entries.first)
        #expect(timeline.policy == .never)
        #expect(entry.isConfigured)
        #expect(entry.cost == -0.49)
        #expect(entry.currencyCode == "EUR")
        #expect(entry.livePowerGrid == -250)
        #expect(entry.livePowerSolar == 250)
        let totals = WidgetEnergyChartSample.totals(of: entry.chartPoints)
        #expect(!entry.chartPoints.isEmpty)
        #expect(entry.gridConsumed == totals.gridConsumed)
        #expect(entry.solarGenerated == totals.solarGenerated)

        let snapshot = await provider.snapshot(for: Self.configuration(server: server), in: context)
        #expect(snapshot.cost == -0.49)
        #expect(snapshot.chartPoints.count == entry.chartPoints.count)
        #expect(provider.placeholder(in: context).currencyCode == "EUR")
        #expect(connection.sent.isEmpty)
    }

    // MARK: - Failures

    @available(iOS 17, *)
    @Test func withoutAServerTheLoadFails() async throws {
        Current.servers = FakeServerManager()
        let timeline = await provider.timeline(
            for: Self.configuration(serverId: "gone"),
            in: WidgetTestTimelineContext()
        )
        let entry = try #require(timeline.entries.first)
        #expect(!entry.isConfigured)
        #expect(entry.loadFailed)
        #expect(entry.period == .today)
    }

    /// A server with no URL to reach it from here reports the lost connection rather than a failure
    /// to load, and sends nothing.
    @available(iOS 17, *)
    @Test func aServerWithoutAnActiveURLReportsNoConnection() async throws {
        let (server, connection) = install(offline: true) { _ in .failure(widgetStubUnexpected) }
        let entry = await provider.snapshot(
            for: Self.configuration(server: server),
            in: WidgetTestTimelineContext()
        )
        #expect(entry.noConnection)
        #expect(!entry.isConfigured)
        #expect(!entry.loadFailed)
        #expect(entry.serverName == "Fake Server")
        #expect(connection.sent.isEmpty)
    }

    @available(iOS 17, *)
    @Test func preferencesThatFailToLoadAreALoadFailure() async throws {
        let (server, connection) = install { _ in .failure(widgetStubUnexpected) }
        Current.date = { Self.today(hour: 12) }
        let timeline = await provider.timeline(
            for: Self.configuration(server: server),
            in: WidgetTestTimelineContext()
        )
        let entry = try #require(timeline.entries.first)
        #expect(entry.loadFailed)
        #expect(!entry.isConfigured)
        #expect(entry.widgetURL.absoluteString.contains("energy"))
        #expect(entry.widgetURL.absoluteString.contains(server.identifier.rawValue))
        #expect(connection.sentCommands == ["energy/get_prefs"])
        #expect(timeline.policy == .after(Self.today(hour: 12).addingTimeInterval(15 * 60)))
    }

    /// A server that never answers ends as a load failure too: a reload without an end would leave the
    /// widget on its placeholders.
    @available(iOS 17, *)
    @Test func aServerThatNeverAnswersIsALoadFailure() async {
        let (server, connection) = install { _ in .failure(widgetStubUnexpected) }
        connection.hold("energy/get_prefs")

        let timeline = await WidgetEnergyAppIntentTimelineProvider.$requestTimeout.withValue(0.05) {
            await provider.timeline(for: Self.configuration(server: server), in: WidgetTestTimelineContext())
        }

        #expect(timeline.entries.first?.loadFailed == true)
        #expect(connection.sentCommands == ["energy/get_prefs"])
    }

    /// The configuration and the live readings have the same deadline: without them the widget shows
    /// what it did get.
    @available(iOS 17, *)
    @Test(arguments: ["config", "states/sensor.solar_power"])
    func aRequestThatNeverAnswersOnlyCostsItsOwnFigure(command: String) async {
        Current.date = { Self.today(hour: 12) }
        let hour = Calendar.current.startOfDay(for: Self.today(hour: 12)).addingTimeInterval(3600)
        let (server, connection) = install { request in
            switch request.type.command {
            case "energy/get_prefs":
                return .success(Self.prefs([
                    ["type": "solar", "stat_energy_from": "solar", "stat_rate": "sensor.solar_power"],
                    ["type": "gas", "stat_energy_from": "gas"],
                ]))
            case "recorder/statistics_during_period":
                return .success(HAData(value: ["solar": [["start": hour.timeIntervalSince1970, "change": 3.0]]]))
            case "config":
                return .success(HAData(value: ["currency": "USD"]))
            case "states/sensor.solar_power":
                return .success(HAData(value: ["state": "250"]))
            default:
                return .failure(widgetStubUnexpected)
            }
        }
        connection.hold(command)

        let entry = await WidgetEnergyAppIntentTimelineProvider.$requestTimeout.withValue(0.05) {
            await provider.snapshot(
                for: Self.configuration(server: server),
                in: WidgetTestTimelineContext(family: .systemSmall)
            )
        }

        #expect(connection.sentCommands.contains(command))
        #expect(entry.isConfigured)
        #expect(entry.solarGenerated == 3)
        #expect(entry.livePowerSolar == (command == "config" ? 250 : nil))
    }

    /// Statistics that make no sense are a load failure, not a day without energy.
    @available(iOS 17, *)
    @Test func statisticsThatCannotBeReadAreALoadFailure() async {
        let (server, connection) = install { request in
            request.type.command == "energy/get_prefs"
                ? .success(Self.prefs([["type": "solar", "stat_energy_from": "solar"]]))
                : .success(HAData(value: ["not", "statistics"]))
        }

        let entry = await provider.snapshot(for: Self.configuration(server: server), in: WidgetTestTimelineContext())

        #expect(entry.loadFailed)
        #expect(connection.sentCommands.contains("recorder/statistics_during_period"))
    }

    /// A dashboard with no sources is simply not set up yet, which is not a failure.
    @available(iOS 17, *)
    @Test func aDashboardWithoutSourcesIsNotConfigured() async throws {
        let (server, connection) = install { request in
            request.type.command == "energy/get_prefs" ? .success(Self.prefs([])) : .failure(widgetStubUnexpected)
        }
        let entry = await provider.snapshot(for: Self.configuration(server: server), in: WidgetTestTimelineContext())
        #expect(!entry.isConfigured)
        #expect(!entry.loadFailed)
        #expect(entry.serverName == "Fake Server")
        #expect(connection.sentCommands == ["energy/get_prefs"])
    }

    // MARK: - Statistics

    /// Every source feeds its own figure, the cost is netted against the compensation and quoted in
    /// the server's currency, gas is read in the unit its meter reports, and the compact families
    /// add the live power of each source.
    @available(iOS 17, *)
    @Test func theStatisticsFillEveryFigureAndTheCompactFamiliesReadLivePower() async throws {
        Current.date = { Self.today(hour: 12) }
        let hour = Calendar.current.startOfDay(for: Self.today(hour: 12)).addingTimeInterval(3600)
        let (server, connection) = install { request in
            switch request.type.command {
            case "energy/get_prefs":
                return .success(Self.prefs([
                    [
                        "type": "grid",
                        "stat_energy_from": "grid_in",
                        "stat_energy_to": "grid_out",
                        "stat_rate": "sensor.grid_power",
                    ],
                    ["type": "solar", "stat_energy_from": "solar", "stat_rate": "sensor.solar_power"],
                    [
                        "type": "battery",
                        "stat_energy_from": "battery_out",
                        "stat_energy_to": "battery_in",
                        "power_config": [
                            "stat_rate_from": "sensor.battery_from",
                            "stat_rate_to": "sensor.battery_to",
                            "stat_rate": "sensor.battery_net",
                            "stat_rate_inverted": true,
                        ],
                    ],
                    ["type": "gas", "stat_energy_from": "gas", "stat_cost": "gas_cost"],
                ]))
            case "energy/info":
                return .success(HAData(value: [
                    "cost_sensors": ["grid_in": "grid_cost", "grid_out": "grid_comp"],
                    "solar_forecast_domains": [String](),
                ]))
            case "config":
                return .success(HAData(value: ["currency": "USD", "unit_system": ["length": "mi"]]))
            case "recorder/get_statistics_metadata":
                return .success(HAData(value: [
                    ["statistic_id": "gas", "unit_class": "volume", "display_unit_of_measurement": "CCF"],
                ]))
            case "recorder/statistics_during_period":
                #expect((request.data["units"] as? [String: String])?["volume"] == "CCF")
                #expect(request.data["period"] as? String == "hour")
                return .success(HAData(value: [
                    "grid_in": [["start": hour.timeIntervalSince1970, "change": 4.0]],
                    "grid_out": [["start": hour.timeIntervalSince1970, "change": 1.0]],
                    "solar": [["start": hour.timeIntervalSince1970, "change": 3.0]],
                    "battery_out": [["start": hour.timeIntervalSince1970, "change": 0.5]],
                    "battery_in": [["start": hour.timeIntervalSince1970, "change": 1.5]],
                    "gas": [["start": hour.timeIntervalSince1970, "change": 2.0]],
                    "grid_cost": [["start": hour.timeIntervalSince1970, "change": 1.2]],
                    "grid_comp": [["start": hour.timeIntervalSince1970, "change": 0.2]],
                    "gas_cost": [["start": hour.timeIntervalSince1970, "change": 0.5]],
                ]))
            case "states/sensor.grid_power":
                return .success(HAData(value: ["state": "1.5", "attributes": ["unit_of_measurement": "kW"]]))
            case "states/sensor.solar_power":
                return .success(HAData(value: ["state": "0.002", "attributes": ["unit_of_measurement": "MW"]]))
            case "states/sensor.battery_from":
                return .success(HAData(value: ["state": "300", "attributes": ["unit_of_measurement": "W"]]))
            case "states/sensor.battery_to":
                return .success(HAData(value: ["state": "100"]))
            case "states/sensor.battery_net":
                return .success(HAData(value: ["state": "50"]))
            default:
                return .failure(widgetStubUnexpected)
            }
        }

        let entry = await provider.snapshot(
            for: Self.configuration(server: server),
            in: WidgetTestTimelineContext(family: .systemSmall)
        )

        #expect(entry.isConfigured)
        #expect(!entry.loadFailed)
        #expect(entry.gridConsumed == 4)
        #expect(entry.gridReturned == 1)
        #expect(entry.solarGenerated == 3)
        #expect(entry.batteryDischarged == 0.5)
        #expect(entry.batteryCharged == 1.5)
        #expect(entry.gasConsumed == 2)
        #expect(entry.gasUnit == "CCF")
        #expect(abs((entry.cost ?? 0) - 1.5) < 0.0001)
        #expect(entry.currencyCode == "USD")
        #expect(entry.chartPoints == [
            WidgetEnergyEntry.ChartPoint(
                date: hour,
                grid: 4,
                solar: 3,
                gridReturned: 1,
                batteryCharged: 1.5,
                batteryDischarged: 0.5
            ),
        ])
        #expect(entry.livePowerGrid == 1500)
        #expect(entry.livePowerSolar == 2000)
        // 300 W out, 100 W in, and a net sensor reading 50 W the other way round.
        #expect(entry.livePowerBattery == 150)
        #expect(connection.sentCommands.contains("config"))
    }

    /// The chart-and-totals families skip the live readings, and a home without gas or money
    /// skips the configuration request too.
    @available(iOS 17, *)
    @Test func theLargerFamiliesSkipLivePowerAndTheConfiguration() async throws {
        Current.date = { Self.today(hour: 12) }
        let hour = Calendar.current.startOfDay(for: Self.today(hour: 12)).addingTimeInterval(3600)
        let (server, connection) = install { request in
            switch request.type.command {
            case "energy/get_prefs":
                return .success(Self.prefs([[
                    "type": "grid",
                    "stat_energy_from": "grid_in",
                    "stat_rate": "sensor.grid",
                ]]))
            case "recorder/statistics_during_period":
                return .success(HAData(value: ["grid_in": [["start": hour.timeIntervalSince1970, "change": 2.0]]]))
            default:
                return .failure(widgetStubUnexpected)
            }
        }

        let entry = await provider.snapshot(
            for: Self.configuration(server: server),
            in: WidgetTestTimelineContext(family: .systemMedium)
        )
        #expect(entry.gridConsumed == 2)
        #expect(entry.cost == nil)
        #expect(entry.currencyCode == nil)
        #expect(entry.gasUnit == nil)
        #expect(entry.livePowerGrid == nil)
        #expect(connection.sentCommands == [
            "energy/get_prefs",
            "energy/info",
            "recorder/statistics_during_period",
        ])
    }

    /// A gas meter that reports energy is read in kWh with no volume conversion requested.
    @available(iOS 17, *)
    @Test func anEnergyClassGasMeterIsReadInKilowattHours() async throws {
        Current.date = { Self.today(hour: 12) }
        let hour = Calendar.current.startOfDay(for: Self.today(hour: 12)).addingTimeInterval(3600)
        let (server, _) = install { request in
            switch request.type.command {
            case "energy/get_prefs":
                return .success(Self.prefs([["type": "gas", "stat_energy_from": "gas"]]))
            case "recorder/get_statistics_metadata":
                return .success(HAData(value: [["statistic_id": "gas", "unit_class": "energy"]]))
            case "recorder/statistics_during_period":
                #expect((request.data["units"] as? [String: String])?["volume"] == nil)
                return .success(HAData(value: ["gas": [["start": hour.timeIntervalSince1970, "change": 7.0]]]))
            default:
                return .failure(widgetStubUnexpected)
            }
        }

        let entry = await provider.snapshot(for: Self.configuration(server: server), in: WidgetTestTimelineContext())
        #expect(entry.gasConsumed == 7)
        #expect(entry.gasUnit == WidgetEnergyStyle.energyUnit)
    }

    /// A volume meter whose unit is unknown, or one the recorder can't convert to, is read in the
    /// home's own measurement system.
    @available(iOS 17, *)
    @Test func aVolumeGasMeterWithoutAUsableUnitFollowsTheMeasurementSystem() async throws {
        Current.date = { Self.today(hour: 12) }
        let hour = Calendar.current.startOfDay(for: Self.today(hour: 12)).addingTimeInterval(3600)
        for (length, metadataUnit, expected) in [
            ("km", "furlongs", "m³"),
            ("mi", nil, "ft³"),
            (nil, nil, "m³"),
        ] as [(String?, String?, String)] {
            let (server, _) = install { request in
                switch request.type.command {
                case "energy/get_prefs":
                    return .success(Self.prefs([["type": "gas", "stat_energy_from": "gas"]]))
                case "config":
                    var config: [String: Any] = [:]
                    if let length {
                        config["unit_system"] = ["length": length]
                    }
                    return .success(HAData(value: config))
                case "recorder/get_statistics_metadata":
                    var item: [String: Any] = ["statistic_id": "gas", "unit_class": "volume"]
                    item["display_unit_of_measurement"] = metadataUnit
                    return .success(HAData(value: [item]))
                case "recorder/statistics_during_period":
                    #expect((request.data["units"] as? [String: String])?["volume"] == expected)
                    return .success(HAData(value: ["gas": [["start": hour.timeIntervalSince1970, "change": 1.0]]]))
                default:
                    return .failure(widgetStubUnexpected)
                }
            }
            let entry = await provider.snapshot(
                for: Self.configuration(server: server),
                in: WidgetTestTimelineContext()
            )
            #expect(entry.gasUnit == expected)
        }
    }

    /// A statistics request that fails flags the entry, so the widget offers a retry instead of
    /// showing an empty day.
    @available(iOS 17, *)
    @Test func aFailedStatisticsRequestIsALoadFailure() async throws {
        Current.date = { Self.today(hour: 2) }
        let (server, connection) = install { request in
            request.type.command == "energy/get_prefs"
                ? .success(Self.prefs([["type": "solar", "stat_energy_from": "solar"]]))
                : .failure(widgetStubUnexpected)
        }
        let entry = await provider.snapshot(for: Self.configuration(server: server), in: WidgetTestTimelineContext())
        #expect(entry.loadFailed)
        #expect(entry.isConfigured)
        #expect(entry.period == .today)
        // No fallback query for the early morning: a failure is not an empty day.
        #expect(connection.sentCommands.filter { $0 == "recorder/statistics_during_period" }.count == 1)
    }

    /// A source without statistic ids leaves nothing to query.
    @available(iOS 17, *)
    @Test func sourcesWithoutStatisticsSendNoStatisticsRequest() async throws {
        Current.date = { Self.today(hour: 12) }
        let (server, connection) = install { request in
            request.type.command == "energy/get_prefs"
                ? .success(Self.prefs([["type": "solar"]]))
                : .failure(widgetStubUnexpected)
        }
        let entry = await provider.snapshot(for: Self.configuration(server: server), in: WidgetTestTimelineContext())
        #expect(entry.isConfigured)
        #expect(!entry.hasStatistics)
        #expect(!connection.sentCommands.contains("recorder/statistics_during_period"))
    }

    // MARK: - Early-morning fallback

    /// Before five in the morning an empty "today" is replaced by yesterday's figures.
    @available(iOS 17, *)
    @Test func anEmptyEarlyMorningShowsYesterday() async throws {
        Current.date = { Self.today(hour: 2) }
        let yesterday = Calendar.current.date(
            byAdding: .day,
            value: -1,
            to: Calendar.current.startOfDay(for: Self.today(hour: 2))
        ) ?? Date()
        let calls = StatisticsCalls()
        let (server, _) = install { request in
            switch request.type.command {
            case "energy/get_prefs":
                return .success(Self.prefs([["type": "solar", "stat_energy_from": "solar"]]))
            case "recorder/statistics_during_period":
                if calls.next() == 0 {
                    return .success(HAData(value: [String: Any]()))
                }
                return .success(HAData(value: ["solar": [["start": yesterday.timeIntervalSince1970, "change": 9.0]]]))
            default:
                return .failure(widgetStubUnexpected)
            }
        }
        let entry = await provider.snapshot(for: Self.configuration(server: server), in: WidgetTestTimelineContext())
        #expect(entry.period == .yesterday)
        #expect(entry.solarGenerated == 9)
    }

    /// When yesterday is empty too, the widget keeps the period that was picked.
    @available(iOS 17, *)
    @Test func anEmptyYesterdayKeepsToday() async throws {
        Current.date = { Self.today(hour: 2) }
        let calls = StatisticsCalls()
        let (server, _) = install { request in
            switch request.type.command {
            case "energy/get_prefs":
                return .success(Self.prefs([["type": "solar", "stat_energy_from": "solar"]]))
            case "recorder/statistics_during_period":
                _ = calls.next()
                return .success(HAData(value: [String: Any]()))
            default:
                return .failure(widgetStubUnexpected)
            }
        }
        let entry = await provider.snapshot(for: Self.configuration(server: server), in: WidgetTestTimelineContext())
        #expect(entry.period == .today)
        #expect(!entry.hasStatistics)
        #expect(calls.next() == 2)
    }

    // MARK: - Pure helpers

    @available(iOS 17, *)
    @Test func costIdsComeFromTheSourceOrTheServersCostSensors() {
        let ids = WidgetEnergyAppIntentTimelineProvider.costStatIds(
            gridSources: [
                EnergySource(type: "grid", statEnergyFrom: "a", statEnergyTo: "b"),
                EnergySource(type: "grid", statEnergyFrom: "c", statCost: "c_cost", statCompensation: "c_comp"),
            ],
            gasSources: [EnergySource(type: "gas", statEnergyFrom: "g")],
            info: EnergyInfo(costSensors: ["a": "a_cost", "b": "b_comp", "g": "g_cost"], solarForecastDomains: [])
        )
        #expect(ids.cost == ["a_cost", "c_cost", "g_cost"])
        #expect(ids.compensation == ["b_comp", "c_comp"])

        let none = WidgetEnergyAppIntentTimelineProvider.costStatIds(
            gridSources: [EnergySource(type: "grid", statEnergyFrom: "a")],
            info: nil
        )
        #expect(none.cost.isEmpty)
        #expect(none.compensation.isEmpty)
        #expect(WidgetEnergyAppIntentTimelineProvider.netCost(
            cost: ["x"],
            compensation: ["y"],
            in: EnergyStatistics(byStatId: [:])
        ) == nil)
    }

    // MARK: - Helpers

    /// Registers one server whose API answers through `respond`.
    private func install(
        offline: Bool = false,
        _ respond: @escaping WidgetStubConnection.Responder
    ) -> (Server, WidgetStubConnection) {
        let servers = FakeServerManager()
        var info = ServerInfo.fake()
        if offline {
            info.connection.set(address: nil, for: .external)
        }
        let server = servers.add(identifier: .init(rawValue: "energy-server"), serverInfo: info)
        Current.servers = servers
        let connection = WidgetStubConnection(respond: respond)
        let api = HomeAssistantAPI(server: server)
        api.connection = connection
        Current.setCachedApi(api, for: server.identifier)
        return (server, connection)
    }

    @available(iOS 17, *)
    private static func configuration(server: Server) -> WidgetEnergyAppIntent {
        configuration(serverId: server.identifier.rawValue)
    }

    @available(iOS 17, *)
    private static func configuration(serverId: String) -> WidgetEnergyAppIntent {
        let configuration = WidgetEnergyAppIntent()
        configuration.server = .init(identifier: .init(rawValue: serverId))
        configuration.source = .auto
        configuration.period = .today
        return configuration
    }

    private static func prefs(_ sources: [[String: Any]]) -> HAData {
        HAData(value: ["energy_sources": sources, "device_consumption": [[String: Any]]()])
    }

    private static func today(hour: Int) -> Date {
        Calendar.current.date(bySettingHour: hour, minute: 30, second: 0, of: Date()) ?? Date()
    }

    /// Counts the statistics requests, so the fallback query can be told apart from the first one.
    private final class StatisticsCalls: @unchecked Sendable {
        private let lock = NSLock()
        private var count = 0

        func next() -> Int {
            lock.lock()
            defer { lock.unlock() }
            count += 1
            return count - 1
        }
    }
}
