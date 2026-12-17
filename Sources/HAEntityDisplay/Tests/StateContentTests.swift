import Foundation
import HAEntityDisplay
import Testing

/// The rules of the frontend's `state-display` element (`src/state-display/state-display.ts`),
/// which has no tests of its own in the frontend.
struct StateContentTests {
    private let now = TestFixtures.date(iso: "2026-12-16T12:00:00+00:00")
    private var formatter: EntityDisplayFormatter { .english(now: now) }

    private func entity(
        _ entityId: String,
        _ state: String,
        _ attributes: [String: Any] = [:],
        lastChanged: Date? = nil,
        lastUpdated: Date? = nil
    ) -> DisplayEntity {
        DisplayEntity(
            entityId: entityId,
            state: state,
            attributes: attributes,
            lastChanged: lastChanged,
            lastUpdated: lastUpdated
        )
    }

    // MARK: - Tables

    @Test func defaultContentPerDomain() {
        #expect(StateContent.defaultContent(domain: "climate") == ["state", "current_temperature"])
        #expect(StateContent.defaultContent(domain: "cover") == ["state", "current_position"])
        #expect(StateContent.defaultContent(domain: "fan") == ["percentage"])
        #expect(StateContent.defaultContent(domain: "humidifier") == ["state", "current_humidity"])
        #expect(StateContent.defaultContent(domain: "light") == ["brightness"])
        #expect(StateContent.defaultContent(domain: "timer") == ["remaining_time"])
        #expect(StateContent.defaultContent(domain: "update") == ["install_status"])
        #expect(StateContent.defaultContent(domain: "valve") == ["state", "current_position"])
        #expect(StateContent.defaultContent(domain: "sensor") == ["state"])
        #expect(StateContent.defaultContentDomains.count == 8)
    }

    @Test func hiddenZeroAttributesPerDomain() {
        #expect(StateContent.hiddenZeroAttributesDomains == [
            .valve: [.currentPosition],
            .cover: [.currentPosition],
            .fan: [.percentage],
            .light: [.brightness],
        ])
    }

    @Test func specialContentPerDomain() {
        #expect(StateContent.specialContentDomains == [.timer: [.remainingTime], .update: [.installStatus]])
    }

    @Test func separatorIsASpacedMiddleDot() {
        #expect(StateContent.separator == " \u{00B7} ")
    }

    // MARK: - State

    @Test func stateOfAnOrdinaryEntityIsItsStateInWords() {
        let sensor = entity("sensor.power", "1234.5", ["unit_of_measurement": "W"])
        #expect(formatter.stateContent(sensor) == [.text("1,234.5\u{00A0}W")])
    }

    @Test func unavailableReadsAsADashWhenAskedTo() {
        let sensor = entity("sensor.power", "unavailable", ["unit_of_measurement": "W"])
        #expect(formatter.stateContentText(sensor) == "Unavailable")
        #expect(formatter.stateContentText(sensor, dashUnavailable: true) == "—")
        #expect(formatter.stateContentText(entity("button.restart", "unknown"), dashUnavailable: true) == "—")
    }

    @Test(arguments: EntityDomain.timestampState)
    func stateOfATimestampDomainIsARelativeTime(domain: EntityDomain) {
        let stateObj = entity("\(domain.rawValue).test", "2026-12-16T11:55:00+00:00")
        #expect(formatter.stateContentText(stateObj) == "5 minutes ago")
    }

    @Test func relativeTimesStartWithACapital() {
        #expect(formatter.stateContentText(entity("button.restart", "2026-12-15T10:00:00+00:00")) == "Yesterday")
        #expect(formatter.stateContentText(entity("button.restart", "2026-12-16T12:00:00+00:00")) == "Now")
        #expect(formatter.stateContentText(entity("scene.movie", "2026-12-16T12:10:00+00:00")) == "In 10 minutes")
    }

    @Test func unavailableTimestampDomainReadsAsItsState() {
        #expect(formatter.stateContentText(entity("button.restart", "unknown")) == "Unknown")
        #expect(formatter.stateContentText(entity("button.restart", "unavailable")) == "Unavailable")
    }

    @Test func timestampSensorIsARelativeTimeAndUptimeATotal() {
        let timestamp = entity("sensor.last_boot", "2026-12-16T10:00:00+00:00", ["device_class": "timestamp"])
        let uptime = entity("sensor.uptime", "2026-12-16T10:00:00+00:00", ["device_class": "uptime"])
        #expect(formatter.stateContentText(timestamp) == "2 hours ago")
        #expect(formatter.stateContentText(uptime) == "2 hours")
        #expect(formatter.stateContent(uptime) == [
            .timestamp(StateContentTimestamp(
                date: TestFixtures.date(iso: "2026-12-16T10:00:00+00:00"),
                format: TimestampRenderingFormat(type: .total),
                capitalize: true
            )),
        ])
    }

    @Test func stateThatIsNotADateReadsAsInvalid() {
        #expect(formatter.stateContentText(entity("button.restart", "soon")) == "Invalid timestamp")
    }

    @Test func timeFormatReplacesTheDefaultFormat() {
        let button = entity("button.restart", "2026-12-15T10:00:00+00:00")
        func text(_ type: TimestampRenderingType, _ style: TimestampRenderingStyle? = nil) -> String {
            formatter.stateContentText(button, timeFormat: TimestampRenderingFormat(type: type, style: style))
        }
        #expect(text(.relative) == "Yesterday")
        #expect(text(.total) == "1 day")
        #expect(text(.date) == "December 15, 2026")
        #expect(text(.date, .short) == "12/15/2026")
        #expect(text(.time) == "10:00 AM")
        #expect(text(.time, .long) == "10:00:00 AM")
        #expect(text(.datetime) == "December 15, 2026 at 10:00 AM")
        #expect(text(.datetime, .short) == "12/15/2026, 10:00 AM")
        #expect(text(.unknown) == "Invalid display format")
    }

    // MARK: - Names

    @Test func nameAndEntityId() {
        let light = entity("light.kitchen", "on", ["brightness": 128])
        #expect(formatter.stateContentText(light, content: ["name", "state"], name: "Kitchen") == "Kitchen · On")
        // Without a name there is nothing to show for it.
        #expect(formatter.stateContentText(light, content: ["name", "state"]) == "On")
        #expect(formatter.stateContentText(light, content: ["entity-id"]) == "light.kitchen")
    }

    @Test func namesAroundTheEntityComeFromTheCaller() {
        let formatter = EntityDisplayFormatter.english { _, type in
            switch type {
            case .device: return "Hue bulb"
            case .area: return "Kitchen"
            case .floor: return ""
            case .parentDevice: return nil
            }
        }
        let light = entity("light.kitchen", "on")
        #expect(
            formatter.stateContentText(
                light,
                content: ["device_name", "area_name", "floor_name", "parent_device_name"]
            ) ==
                "Hue bulb · Kitchen"
        )
    }

    // MARK: - Moments in time

    @Test func lastChangedAndLastUpdatedAreRelativeTimes() {
        let light = entity(
            "light.kitchen",
            "on",
            lastChanged: TestFixtures.date(iso: "2026-12-16T09:00:00+00:00"),
            lastUpdated: TestFixtures.date(iso: "2026-12-16T11:59:30+00:00")
        )
        #expect(formatter.stateContentText(light, content: ["last_changed"]) == "3 hours ago")
        #expect(formatter.stateContentText(light, content: ["last_updated"]) == "30 seconds ago")
        // The spellings of older dashboards.
        #expect(formatter.stateContentText(light, content: ["last-changed"]) == "3 hours ago")
        #expect(formatter.stateContentText(light, content: ["last-updated"]) == "30 seconds ago")
        #expect(formatter.stateContentText(light, content: ["state", "last_changed"]) == "On · 3 hours ago")
    }

    @Test func lastChangedOfAnEntityThatHasNoneIsLeftOut() {
        #expect(formatter.stateContentText(entity("light.kitchen", "on"), content: ["state", "last_changed"]) == "On")
    }

    @Test func lastTriggeredComesFromTheAttribute() {
        let automation = entity("automation.lights", "on", ["last_triggered": "2026-12-14T12:00:00+00:00"])
        #expect(formatter.stateContentText(automation, content: ["last_triggered"]) == "2 days ago")
        #expect(formatter.stateContentText(
            entity("automation.lights", "on", ["last_triggered": NSNull()]),
            content: ["last_triggered"]
        ) == "on")
    }

    @Test func inputDatetimeTimestampIsInSeconds() {
        let seconds = TestFixtures.date(iso: "2026-12-16T13:00:00+00:00").timeIntervalSince1970
        let input = entity("input_datetime.wake", "2026-12-16 13:00:00", ["timestamp": seconds])
        #expect(formatter.stateContentText(input, content: ["timestamp"]) == "In 1 hour")
    }

    @Test func sunAttributesAreRelativeTimes() {
        let sun = entity("sun.sun", "above_horizon", ["next_setting": "2026-12-16T16:30:00+00:00", "elevation": 12.5])
        #expect(formatter.stateContentText(sun, content: ["next_setting"]) == "In 5 hours")
        #expect(formatter.stateContentText(sun, content: ["elevation"]) == "12.5°")
    }

    @Test func timerFinishesAtIsADateAndTime() {
        let timer = entity("timer.laundry", "active", [
            "remaining": "0:10:00",
            "finishes_at": "2026-12-16T12:10:00+00:00",
        ])
        #expect(formatter.stateContentText(timer, content: ["finishes_at"]) == "December 16, 2026 at 12:10 PM")
    }

    @Test func calendarTimesAreRelativeAndInvalidOnesSaySo() {
        let calendar = entity("calendar.home", "off", ["start_time": "2026-12-17 13:00:00", "end_time": "tomorrow"])
        #expect(formatter.stateContentText(calendar, content: ["start_time"]) == "Tomorrow")
        #expect(formatter.stateContentText(calendar, content: ["end_time"]) == "Invalid timestamp")
    }

    // MARK: - Attributes

    @Test func otherContentIsAnAttribute() {
        let climate = entity("climate.living_room", "heat", ["current_temperature": 21.5, "hvac_action": "heating"])
        #expect(
            formatter.stateContentText(climate, content: ["hvac_action", "current_temperature"]) ==
                "heating · 21.5\u{00A0}°C"
        )
    }

    @Test func attributeTheEntityDoesNotHaveIsLeftOut() {
        let climate = entity("climate.living_room", "heat", ["current_temperature": NSNull()])
        #expect(
            formatter
                .stateContent(climate, content: ["state", "current_temperature", "humidity"]) == [.text("Heat")]
        )
    }

    @Test func nothingToShowFallsBackToTheState() {
        #expect(formatter.stateContent(entity("light.kitchen", "on"), content: ["effect"]) == [.text("On")])
        #expect(formatter.stateContent(entity("light.kitchen", "on"), content: []) == [.text("On")])
    }

    @Test func zeroIsOnlyHiddenForTheListedAttributes() {
        // A cover's tilt of 0 is shown, its position of 0 is not.
        let cover = entity("cover.blind", "closed", ["current_position": 0, "current_tilt_position": 0])
        #expect(
            formatter
                .stateContentText(cover, content: ["state", "current_position", "current_tilt_position"]) ==
                "Closed · 0%"
        )
        // And a position of 0 is hidden whatever the state.
        #expect(formatter.stateContentText(entity("cover.blind", "open", ["current_position": 0])) == "Open")
        let climate = entity("climate.living_room", "heat", ["current_temperature": 0])
        #expect(formatter.stateContentText(climate) == "Heat · 0\u{00A0}°C")
    }

    // MARK: - Timer

    @Test func runningTimerCountsDown() {
        let timer = entity("timer.laundry", "active", [
            "remaining": "0:10:00",
            "finishes_at": "2026-12-16T12:01:30+00:00",
        ])
        let pieces = formatter.stateContent(timer)
        #expect(pieces == [
            .timerRemaining(StateContentTimer(
                state: "active",
                remaining: 600,
                finishesAt: TestFixtures.date(iso: "2026-12-16T12:01:30+00:00"),
                stateDisplay: "Active"
            )),
        ])
        #expect(pieces.first?.changesOverTime == true)
        #expect(formatter.stateContentText(timer) == "1:30")
        // A second later, from the same piece.
        let later = EntityDisplayFormatter.english(now: now.addingTimeInterval(1))
        #expect(pieces.map(later.text(for:)) == ["1:29"])
        // And once it has run out, the state.
        let after = EntityDisplayFormatter.english(now: now.addingTimeInterval(120))
        #expect(pieces.map(after.text(for:)) == ["Active"])
    }

    @Test func idleAndPausedTimers() {
        let idle = entity("timer.laundry", "idle", ["duration": "0:10:00"])
        #expect(formatter.stateContentText(idle) == "Idle")
        #expect(formatter.stateContent(idle).first?.changesOverTime == false)
        let paused = entity("timer.laundry", "paused", ["remaining": "0:01:30"])
        #expect(formatter.stateContentText(paused) == "1:30 (Paused)")
        let hours = entity("timer.oven", "paused", ["remaining": "1:01:05"])
        #expect(formatter.stateContentText(hours) == "1:01:05 (Paused)")
    }

    @Test func remainingTimeOnlyMeansSomethingForATimer() {
        #expect(formatter.stateContentText(entity("light.kitchen", "on"), content: ["remaining_time"]) == "On")
    }

    // MARK: - Update

    @Test func updateReadsItsInstallStatus() {
        func update(_ state: String, _ attributes: [String: Any] = [:]) -> String {
            formatter.stateContentText(entity("update.core", state, attributes))
        }
        #expect(update("on") == "Update available")
        #expect(update("off") == "Up-to-date")
        #expect(update("on", ["in_progress": true, "supported_features": 1]) == "Installing")
        #expect(
            update("on", ["in_progress": true, "supported_features": 5, "update_percentage": NSNull()]) ==
                "Preparing"
        )
        #expect(update("on", ["in_progress": true, "supported_features": 5]) == "Preparing")
        #expect(
            update("on", ["in_progress": true, "supported_features": 5, "update_percentage": 42]) ==
                "Installing (42%)"
        )
        #expect(
            update("on", [
                "in_progress": true,
                "supported_features": 5,
                "update_percentage": 42.25,
                "display_precision": 1,
            ]) == "Installing (42.3%)"
        )
        // An install can be in progress while the state is off, when downgrading.
        #expect(update("off", ["in_progress": true, "supported_features": 1]) == "Installing")
        #expect(update("off", ["latest_version": "2.0", "skipped_version": "2.0"]) == "2.0")
        #expect(update("off", ["latest_version": "2.0", "skipped_version": "1.9"]) == "Up-to-date")
        #expect(update("unavailable") == "Unavailable")
    }

    // MARK: - stateContentHasTimestamp

    @Test func contentHasTimestamp() {
        func has(_ entityId: String?, _ attributes: [String: Any]? = nil, _ content: [String]? = nil) -> Bool {
            StateContent.stateContentHasTimestamp(entityId: entityId, attributes: attributes, content: content)
        }
        #expect(has(nil, nil, ["last_changed"]))
        #expect(has("light.kitchen", nil, ["state", "last_updated"]))
        #expect(has("automation.lights", nil, ["last_triggered"]))
        #expect(!has(nil, nil, nil))
        #expect(!has("light.kitchen", nil, nil))
        #expect(has("button.restart", nil, nil))
        #expect(has("button.restart", nil, ["state"]))
        #expect(!has("button.restart", nil, ["name"]))
        #expect(!has("button.restart", nil, []))
        #expect(has("sensor.boot", ["device_class": "timestamp"], nil))
        #expect(has("sensor.boot", ["device_class": "uptime"], ["state"]))
        #expect(!has("sensor.power", ["device_class": "power"], nil))
        #expect(!has("binary_sensor.boot", ["device_class": "timestamp"], nil))
        #expect(has("sun.sun", nil, ["next_rising"]))
        #expect(has("timer.laundry", nil, ["finishes_at"]))
        #expect(has("input_datetime.wake", nil, ["timestamp"]))
        #expect(!has("sensor.power", nil, ["timestamp"]))
    }

    @Test func piecesSayWhetherTheyChangeOverTime() {
        let date = TestFixtures.date(iso: "2026-12-16T10:00:00+00:00")
        #expect(!StateContentPiece.text("On").changesOverTime)
        #expect(StateContentPiece.timestamp(StateContentTimestamp(date: date)).changesOverTime)
        #expect(StateContentPiece.timestamp(
            StateContentTimestamp(date: date, format: TimestampRenderingFormat(type: .total))
        ).changesOverTime)
        #expect(!StateContentPiece.timestamp(
            StateContentTimestamp(date: date, format: TimestampRenderingFormat(type: .date))
        ).changesOverTime)
        #expect(!StateContentPiece.timestamp(StateContentTimestamp(date: nil)).changesOverTime)
    }
}
