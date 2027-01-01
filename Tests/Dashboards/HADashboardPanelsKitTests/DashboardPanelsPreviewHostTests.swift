import Foundation
import HADashboardPanelsKit
import HADashboardUIKit
import Testing

// swiftformat:disable hoistAwait hoistTry

/// What the fixture host answers the pages with: worked out from what is asked, never from the
/// clock, so the snapshots and the demo draw the same thing each time.
@MainActor
struct DashboardPanelsPreviewHostTests {
    private let morning = DashboardPanelsPreviewFixtures.morning

    @Test func historyHasPointsForEachEntityAskedForInsideTheStretch() async throws {
        let host = DashboardPanelsPreviewHost()

        let history = try #require(await host.history(
            of: ["sensor.living_room_temperature", "light.ceiling", "sensor.gone"],
            in: morning
        ))

        #expect(Set(history.keys) == ["sensor.living_room_temperature", "light.ceiling", "sensor.gone"])
        let temperatures = try #require(history["sensor.living_room_temperature"])
        #expect(temperatures.count == 12)
        #expect(temperatures.allSatisfy { morning.contains($0.date) && Double($0.state) != nil })
        #expect(history["light.ceiling"]?.map(\.state) == ["off", "on", "off", "on", "off"])
        #expect(history["sensor.gone"] == [])
        #expect(try await #require(host.history(of: ["light.ceiling"], in: morning)) == [
            "light.ceiling": history["light.ceiling"] ?? [],
        ])
    }

    @Test func wordsAreGivenForTheirIntegrationAndCategoryOnly() async throws {
        let host = DashboardPanelsPreviewHost()
        host.flowWords = ["component.zha.config_panel.zha_options.title": "Global options"]

        let asked = try await host.dataEntryFlow(.translations(category: .configPanel, integrations: ["zha"])).get()
        #expect(asked == ["resources": ["component.zha.config_panel.zha_options.title": "Global options"]])
        let other = try await host.dataEntryFlow(.translations(category: .config, integrations: ["zha"])).get()
        #expect(other["resources"]?["component.zha.config_panel.zha_options.title"] == nil)
    }

    @Test func theStartupIsToldAsSetAndThenNoMoreIsSaid() async {
        let host = DashboardPanelsPreviewHost()
        host.bootstrapProgressMessages = [
            DashboardStartupPreviewFixtures.settingUp, DashboardStartupPreviewFixtures.wrappingUp,
        ]

        var phases: [BootstrapPhase] = []
        for await message in host.bootstrapProgress() {
            phases.append(BootstrapProgress(value: message).phase)
            if phases.count == 2 {
                break
            }
        }

        #expect(phases == [.setup, .wrapUp])
        #expect(host.coreState == .running)
    }

    @Test func aServerThatTellsNothingOfItsStartupEndsTheStreamAtOnce() async {
        let host = DashboardPanelsPreviewHost()
        host.bootstrapProgressMessages = nil

        var messages = 0
        for await _ in host.bootstrapProgress() {
            messages += 1
        }

        #expect(messages == 0)
    }

    @Test func theSlowestIntegrationsAreReadFromTheSetupTimes() async throws {
        let host = DashboardPanelsPreviewHost()

        let setups = try await host.system(.integrationSetups).get()
        let slowest = IntegrationSetupTime.slowest(from: setups)

        #expect(slowest.count == 10)
        #expect(slowest.first == IntegrationSetupTime(domain: "esphome", seconds: 28.94))
        #expect(slowest.last == IntegrationSetupTime(domain: "input_boolean", seconds: 0.27))
    }

    @Test func aHostThatCannotReadHistoryAnswersNothing() async {
        let host = DashboardPanelsPreviewHost()
        host.canReadHistory = false

        #expect(await host.history(of: ["light.ceiling"], in: morning) == nil)
        #expect(await host.logbook(of: [], in: morning) == nil)
    }

    @Test func theLogbookIsNewestFirstAndOnlyAboutWhatWasAskedFor() async throws {
        let host = DashboardPanelsPreviewHost()

        let everything = try #require(await host.logbook(of: [], in: morning))
        let lock = try #require(await host.logbook(of: ["lock.front_door"], in: morning))

        let times = everything.compactMap { $0["when"]?.doubleValue }
        #expect(times.count == everything.count)
        #expect(times == times.sorted(by: >))
        #expect(times.allSatisfy { morning.contains(Date(timeIntervalSince1970: $0)) })
        #expect(lock.compactMap { $0["state"]?.stringValue } == ["locked", "unlocked"])
    }

    @Test func energyStatisticsCoverTheStretchInItsPeriod() async throws {
        let host = DashboardPanelsPreviewHost()
        let midnight = morning.start.addingTimeInterval(-8 * 3600)
        let day = EnergyDateRange(start: midnight, end: midnight.addingTimeInterval(86400))
        let statistics = await host.energyPreferences.referencedStatistics(info: host.energyInfo())

        let hourly = try #require(await host.energyChanges(of: statistics, in: day, period: .hour))
        let daily = try #require(await host.energyChanges(of: statistics, in: day, period: .day))

        #expect(Set(hourly.byStatistic.keys) == Set(statistics))
        #expect(hourly.byStatistic["sensor.solar_production"]?.count == 24)
        #expect(daily.byStatistic["sensor.solar_production"]?.count == 1)
        let solar = hourly.byStatistic["sensor.solar_production"]?.map(\.value) ?? []
        #expect(solar.reduce(0, +) > 0)
        #expect(solar.first == 0)
        #expect(await host.statisticsMetadata(of: ["sensor.solar_production", "sensor.gone"]).keys.sorted() == [
            "sensor.solar_production",
        ])
    }

    @Test func theSettingsPagesHaveIssuesAndDiscoveredDevices() async throws {
        let host = DashboardPanelsPreviewHost()

        let repairs = try #require(await host.repairs())
        let discovered = await host.discoveredDevices()

        #expect(repairs.issues(showingIgnored: false).count == 2)
        #expect(repairs.issues(showingIgnored: true).count == 3)
        #expect(host.discoveredFlowIds == ["hue-1", "cast-1", "shelly-1"])
        #expect(discovered.rows.map(\.title) == ["Hue Bridge", "Living room TV", "Shelly"])
        #expect(discovered.rows.map(\.integration) == ["Philips Hue", "Google Cast", "Shelly"])
    }

    @Test func whatAPageCannotShowIsRecorded() {
        let host = DashboardPanelsPreviewHost()

        host.presentUnavailable("Adding a device")

        #expect(host.unavailable == ["Adding a device"])
    }

    @Test func theFixtureHomeHasListsACalendarAndUpdatesInUTC() {
        let context = DashboardPanelsPreviewFixtures.context

        #expect(TodoLists.lists(entities: context.states.all, presenter: context.presenter).map(\.name) == [
            "Chores",
            "Shopping list",
        ])
        #expect(CalendarSources.calendars(entities: context.states.all, presenter: context.presenter).map(\.name) == [
            "Family",
        ])
        #expect(context.presenter.timeZone == TimeZone(identifier: "UTC"))
        #expect(context.repairsCount == 2)
        #expect(context.discoveredDevicesCount == 3)
    }

    @Test func theFixtureListsAndCalendarAreRead() async {
        let context = DashboardPanelsPreviewFixtures.context
        var items: [HADashboardValue] = []
        for await values in context.todoItems("todo.shopping") {
            items = values
        }
        var events: [HADashboardValue] = []
        for await values in context.calendarEvents("calendar.family", morning.start, morning.end) {
            events = values
        }

        #expect(items.compactMap { $0["summary"]?.stringValue } == [
            "Milk",
            "Coffee beans",
            "Sourdough bread",
            "AA batteries",
            "Apples",
            "Eggs",
        ])
        #expect(events.count == 3)
    }
}
