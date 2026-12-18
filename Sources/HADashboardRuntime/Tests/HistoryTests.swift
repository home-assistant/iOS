import Foundation
@testable import HADashboardRuntime
import HAKit
import Testing

/// What the history and logbook pages show, and over which stretch of time.
struct HistoryTests {
    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Amsterdam") ?? .current
        calendar.firstWeekday = 2
        return calendar
    }

    /// 2026-12-18 10:25:00 in Amsterdam.
    private let now = Date(timeIntervalSince1970: 1_797_585_900)

    @Test func theAddressNamesTheEntitiesAndTheStretch() {
        let address = HistoryPageAddress(
            address: "/history?entity_id=sensor.a,light.b&start_date=2026-12-17T09:25:00.000Z&end_date=2026-12-18T09:25:00Z"
        )
        #expect(address == HistoryPageAddress(
            entityIds: ["sensor.a", "light.b"],
            start: Date(timeIntervalSince1970: 1_797_499_500),
            end: Date(timeIntervalSince1970: 1_797_585_900)
        ))
    }

    @Test func whatWasPickedIsKeptAsItWas() throws {
        let target = HistoryTarget(
            entityIds: ["sensor.a"],
            deviceIds: ["device"],
            areaIds: ["kitchen"],
            floorIds: ["ground"],
            labelIds: ["energy"]
        )
        let kept = try JSONDecoder().decode(HistoryTarget.self, from: JSONEncoder().encode(target))
        #expect(kept == target)
    }

    @Test func aShortLineIsDrawnAsItIs() {
        let readings: [Double] = [3, 1, 4, 1, 5]
        #expect(HistoryThinning.thin(readings, buckets: 2) { $0 } == readings)
    }

    @Test func aLongLineKeepsItsEndsAndEachBucketsLowAndHigh() {
        // 0, 1, 2, … 99, with a spike of 1000 at 50.
        let readings = (0 ..< 100).map { $0 == 50 ? 1000.0 : Double($0) }
        // Buckets 1–24, 25–49, 50–73 and 74–98, each its low and high in the order they came.
        #expect(HistoryThinning.thin(readings, buckets: 4) { $0 } == [0, 1, 24, 25, 49, 1000, 51, 74, 98, 99])
    }

    @Test func anAddressIsWrittenAsTheFrontendWritesIt() {
        let address = HistoryPageAddress(
            entityIds: ["sensor.a", "light.b"],
            start: Date(timeIntervalSince1970: 1_797_499_500)
        )
        #expect(
            address.address(panel: .history)
                == "/history?entity_id=sensor.a,light.b&start_date=2026-12-17T09:25:00.000Z"
        )
        #expect(HistoryPageAddress(address: address.address(panel: .logbook)) == address)
        #expect(HistoryPageAddress().address(panel: .logbook) == "/logbook")
    }

    @Test func thePanelsAreServedUnderTheFrontendsAddresses() {
        #expect(HistoryPanel.allCases.map(\.rawValue) == ["history", "logbook"])
    }

    @Test func anAddressWithoutAQueryAsksForNothing() {
        #expect(HistoryPageAddress(address: "/history") == HistoryPageAddress())
        #expect(HistoryPageAddress(address: nil) == HistoryPageAddress())
        #expect(HistoryPageAddress(address: "/logbook?entity_id=&start_date=soon") == HistoryPageAddress())
    }

    @Test func withoutAStretchThePageShowsThreeHoursAroundNow() {
        let interval = HistoryPageAddress().interval(now: now, calendar: calendar)
        // 09:00 to 12:00 in Amsterdam.
        #expect(interval == DateInterval(
            start: Date(timeIntervalSince1970: 1_797_580_800),
            end: Date(timeIntervalSince1970: 1_797_591_600)
        ))
    }

    @Test func aStretchWithOnlyAStartRunsToNow() {
        let start = now.addingTimeInterval(-3600)
        #expect(
            HistoryPageAddress(start: start).interval(now: now, calendar: calendar)
                == DateInterval(start: start, end: now)
        )
    }

    @Test func rangesAreTheFrontendsPresetsCountedInTheHomesTimeZone() {
        let midnight = Date(timeIntervalSince1970: 1_797_548_400)
        let endOfToday = midnight.addingTimeInterval(24 * 3600 - 0.001)
        #expect(HistoryRange.allCases.map(\.rawValue) == [
            "today", "yesterday", "this_week", "this_month", "this_year",
            "now-1h", "now-12h", "now-24h", "now-7d", "now-30d",
        ])
        #expect(HistoryRange.today.interval(now: now, calendar: calendar) == DateInterval(
            start: midnight,
            end: endOfToday
        ))
        #expect(
            HistoryRange.yesterday.interval(now: now, calendar: calendar)
                == DateInterval(
                    start: midnight.addingTimeInterval(-24 * 3600),
                    end: midnight.addingTimeInterval(-0.001)
                )
        )
        #expect(
            HistoryRange.lastHour.interval(now: now, calendar: calendar)
                == DateInterval(start: now.addingTimeInterval(-3600), end: now)
        )
        // The week starts on the Monday, the 14th.
        #expect(
            HistoryRange.thisWeek.interval(now: now, calendar: calendar).start
                == midnight.addingTimeInterval(-4 * 24 * 3600)
        )
        #expect(HistoryRange.last7Days.interval(now: now, calendar: calendar).duration == 7 * 24 * 3600)
    }

    @Test func theArrowsStepByMonthsByDaysOrByTheStretchItself() {
        // Whole days: a day at a time.
        let today = HistoryRange.today.interval(now: now, calendar: calendar)
        #expect(
            HistoryRange.shift(today, by: -1, calendar: calendar)
                == HistoryRange.yesterday.interval(now: now, calendar: calendar)
        )
        // A whole month: the month before, to its own last day.
        let month = HistoryRange.thisMonth.interval(now: now, calendar: calendar)
        let november = HistoryRange.shift(month, by: -1, calendar: calendar)
        // 2026-11-01 00:00 to 2026-11-30 23:59:59.999 in Amsterdam.
        #expect(november.start == Date(timeIntervalSince1970: 1_793_487_600))
        #expect(abs(november.end.timeIntervalSince1970 - (1_796_079_600 - 0.001)) < 0.000_1)
        // Anything else: by its own length.
        let threeHours = HistoryPageAddress().interval(now: now, calendar: calendar)
        #expect(
            HistoryRange.shift(threeHours, by: 1, calendar: calendar)
                == DateInterval(start: threeHours.end, duration: 3 * 3600)
        )
    }

    @Test func aTargetStandsForTheEntitiesInIt() {
        var hass = HomeAssistantSnapshot()
        hass.areas = [
            DashboardArea(areaId: "kitchen", name: "Kitchen", floorId: "ground"),
            DashboardArea(areaId: "attic", name: "Attic", floorId: "top"),
        ]
        hass.devices = [
            "hub": DashboardDevice(id: "hub", name: "Hub", areaId: "kitchen"),
            "bulb": DashboardDevice(id: "bulb", name: "Bulb", parentDeviceId: "hub"),
            "fan": DashboardDevice(id: "fan", name: "Fan", areaId: "attic"),
        ]
        hass.entities = [
            "light.bulb": DashboardEntityRegistryEntry(entityId: "light.bulb", deviceId: "bulb"),
            "sensor.hub": DashboardEntityRegistryEntry(entityId: "sensor.hub", deviceId: "hub"),
            "sensor.hub_elsewhere": DashboardEntityRegistryEntry(
                entityId: "sensor.hub_elsewhere", deviceId: "hub", areaId: "attic"
            ),
            "switch.secret": DashboardEntityRegistryEntry(entityId: "switch.secret", areaId: "kitchen", isHidden: true),
            "fan.attic": DashboardEntityRegistryEntry(entityId: "fan.attic", deviceId: "fan"),
            "sensor.gone": DashboardEntityRegistryEntry(entityId: "sensor.gone", deviceId: "hub"),
        ]
        let hasState: (String) -> Bool = { $0 != "sensor.gone" }

        // An area: its devices (and their children), not what has an area of its own, not what is hidden.
        #expect(
            Set(HistoryTarget(areaIds: ["kitchen"]).resolvedEntityIds(in: hass, hasState: hasState))
                == ["light.bulb", "sensor.hub"]
        )
        // A device picked outright: all of its entities, and its children's.
        #expect(
            Set(HistoryTarget(deviceIds: ["hub"]).resolvedEntityIds(in: hass, hasState: hasState))
                == ["sensor.hub", "sensor.hub_elsewhere", "light.bulb"]
        )
        // A floor: its areas.
        // A floor: its areas, with what is placed in them directly.
        #expect(
            Set(HistoryTarget(floorIds: ["top"]).resolvedEntityIds(in: hass, hasState: hasState))
                == ["fan.attic", "sensor.hub_elsewhere"]
        )
        // A hidden entity picked by name stays.
        #expect(
            HistoryTarget(entityIds: ["switch.secret"]).resolvedEntityIds(in: hass, hasState: hasState)
                == ["switch.secret"]
        )
    }

    @Test func theWholeTargetIsInTheAddress() {
        let address = HistoryPageAddress(target: HistoryTarget(entityIds: ["light.a"], areaIds: ["kitchen"]))
        #expect(address.address(panel: .history) == "/history?entity_id=light.a&area_id=kitchen")
        #expect(
            HistoryPageAddress(address: "/logbook?device_id=d1,d2&floor_id=f&label_id=l").target
                == HistoryTarget(deviceIds: ["d1", "d2"], floorIds: ["f"], labelIds: ["l"])
        )
    }

    @Test func numbersShareALineChartWithTheOthersInTheirUnitAndDeviceClass() throws {
        let entities = try [
            #require(Fixtures.entity("sensor.living", "21", ["unit_of_measurement": "°C"])),
            #require(Fixtures.entity("light.kitchen", "on", [:])),
            #require(Fixtures.entity("sensor.power", "120", ["unit_of_measurement": "W"])),
            #require(Fixtures.entity("sensor.bedroom", "19", ["unit_of_measurement": "°C"])),
            #require(Fixtures.entity(
                "sensor.humidity",
                "50",
                ["unit_of_measurement": "%", "device_class": "humidity"]
            )),
            #require(Fixtures.entity("sensor.battery", "80", ["unit_of_measurement": "%", "device_class": "battery"])),
        ]
        let groups = HistoryChartGroups(
            entityIds: [
                "sensor.living", "light.kitchen", "sensor.gone", "sensor.power", "sensor.bedroom",
                "sensor.humidity", "sensor.battery",
            ]
        ) { entityId in entities.first { $0.entityId == entityId } }
        #expect(groups == HistoryChartGroups(
            lines: [
                .init(unit: "°C", entityIds: ["sensor.living", "sensor.bedroom"]),
                .init(unit: "W", entityIds: ["sensor.power"]),
                .init(unit: "%", deviceClass: "humidity", entityIds: ["sensor.humidity"]),
                .init(unit: "%", deviceClass: "battery", entityIds: ["sensor.battery"]),
            ],
            timeline: ["light.kitchen", "sensor.gone"]
        ))
    }
}
