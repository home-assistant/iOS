import Foundation
@testable import HADashboardRuntime
import HAKit
import Testing

/// The rules behind the details that are a row and a little more: automations, scripts, counters,
/// timers, the sun and groups.
struct DetailsRulesTests {
    private func entity(_ entityId: String, _ state: String, _ attributes: [String: Any] = [:]) throws -> HAEntity {
        try #require(Fixtures.entity(entityId, state, attributes))
    }

    // MARK: - The toggle of a row

    @Test func theKindsThatAreTurnedOnAndOffHaveAToggle() throws {
        let toggled = Domain.allCases.filter { domain in
            Fixtures.entity("\(domain.rawValue).x", "on").flatMap { StateCardToggle(entity: $0) } != nil
        }
        #expect(Set(toggled) == [.automation, .remote, .inputBoolean, .switch, .light, .fan, .siren, .camera])
    }

    @Test func aToggleIsOnUnlessTheStateSaysOtherwise() throws {
        #expect(try StateCardToggle(entity: entity("switch.plug", "on")) == StateCardToggle(isOn: true))
        #expect(try StateCardToggle(entity: entity("switch.plug", "off")) == StateCardToggle(isOn: false))
        // A camera is on while it streams or records.
        #expect(try StateCardToggle(entity: entity("camera.door", "streaming"))?.isOn == true)
    }

    @Test func anEntityThatCannotBeReachedSaysSoInstead() throws {
        #expect(try StateCardToggle(entity: entity("switch.plug", "unavailable")) == nil)
        #expect(try StateCardToggle(entity: entity("switch.plug", "on", ["control": "hidden"])) == nil)
    }

    @Test func onAndOffBothStayInReachWhenTheStateIsAGuess() throws {
        let assumed = try StateCardToggle(entity: entity("switch.plug", "on", ["assumed_state": true]))
        #expect(assumed == StateCardToggle(isOn: true, isAssumed: true))
        let unknown = try StateCardToggle(entity: entity("switch.plug", "unknown"))
        #expect(unknown == StateCardToggle(isOn: false, isStateKnown: false))
    }

    @Test func aGroupIsToggledWhenAMemberCanBe() throws {
        let light = try entity("light.lamp", "on")
        let sensor = try entity("sensor.power", "12")
        let members = ["light.lamp": light, "sensor.power": sensor]
        let lights = try entity("group.lights", "on", ["entity_id": ["light.lamp", "sensor.power"]])
        #expect(StateCardToggle(entity: lights) { members[$0] } == StateCardToggle(isOn: true))
        let sensors = try entity("group.sensors", "on", ["entity_id": ["sensor.power"]])
        #expect(StateCardToggle(entity: sensors) { members[$0] } == nil)
        // A member the home does not have cannot be toggled.
        let gone = try entity("group.gone", "on", ["entity_id": ["light.attic"]])
        #expect(StateCardToggle(entity: gone) { members[$0] } == nil)
        // People are home or away, which no switch says.
        let people = try entity("group.people", "home", ["entity_id": ["light.lamp"]])
        #expect(StateCardToggle(entity: people) { members[$0] } == nil)
    }

    // MARK: - Groups

    @Test func aGroupOfOneKindIsShownAsThatKind() throws {
        let off = try entity("light.hall", "off", ["brightness": 0])
        let on = try entity("light.lamp", "on", ["brightness": 180, "friendly_name": "Lamp"])
        let group = try entity("group.lights", "on", [
            "entity_id": ["light.hall", "light.lamp"], "friendly_name": "Lights",
        ])
        #expect(GroupRules.memberIds(of: group) == ["light.hall", "light.lamp"])
        #expect(GroupRules.memberDomain(of: ["light.hall", "light.lamp"]) == .light)
        // The member in the group's own state lends its attributes.
        #expect(GroupRules.baseMember(of: group, members: [off, on])?.entityId == "light.lamp")

        let shown = try #require(GroupRules.entityAsMemberDomain(group, members: [off, on]))
        #expect(shown.entityId == "group.lights")
        #expect(shown.domain == "light")
        #expect(shown.state == "on")
        #expect(shown.attributes.dictionary["brightness"] as? Int == 180)
        #expect(shown.attributes.dictionary["friendly_name"] as? String == "Lights")
        #expect(shown.attributes.dictionary["entity_id"] as? [String] == ["light.hall", "light.lamp"])
    }

    @Test func aGroupOfSeveralKindsOrOfNothingKeepsItsOwnRow() throws {
        let light = try entity("light.lamp", "on")
        let plug = try entity("switch.plug", "on")
        let mixed = try entity("group.mixed", "on", ["entity_id": ["light.lamp", "switch.plug"]])
        #expect(GroupRules.memberDomain(of: ["light.lamp", "switch.plug"]) == nil)
        #expect(GroupRules.entityAsMemberDomain(mixed, members: [light, plug]) == nil)

        let nested = try entity("group.all", "on", ["entity_id": ["group.mixed"]])
        #expect(GroupRules.entityAsMemberDomain(nested, members: [mixed]) == nil)
        let empty = try entity("group.empty", "unknown", ["entity_id": ["light.attic"]])
        #expect(GroupRules.entityAsMemberDomain(empty, members: []) == nil)
        #expect(try GroupRules.memberIds(of: entity("group.none", "unknown")).isEmpty)
    }

    // MARK: - Timers

    private static let now = Date(timeIntervalSince1970: 1_800_000_000)

    @Test func anActiveTimerIsReadOffTheMomentItEnds() {
        let finishes = ISO8601DateFormatter().string(from: Self.now.addingTimeInterval(95))
        let attributes: [String: Any] = ["remaining": "0:05:00", "finishes_at": finishes]
        #expect(TimerRules.remaining(state: "active", attributes: attributes, now: Self.now) == 95)
        // Past its end it has nothing left rather than less than nothing.
        let late = Self.now.addingTimeInterval(200)
        #expect(TimerRules.remaining(state: "active", attributes: attributes, now: late) == 0)
        // Paused, it kept what was left.
        #expect(TimerRules.remaining(state: "paused", attributes: attributes, now: Self.now) == 300)
        #expect(TimerRules.remaining(state: "idle", attributes: [:], now: Self.now) == nil)
    }

    @Test func theTimersHeaderIsAClockOrItsState() {
        #expect(TimerRules.display(state: "idle", stateText: "Idle", remaining: nil) == "Idle")
        #expect(TimerRules.display(state: "active", stateText: "Active", remaining: 95) == "1:35")
        #expect(TimerRules.display(state: "paused", stateText: "Paused", remaining: 3700) == "1:01:40 (Paused)")
        #expect(TimerRules.display(state: "active", stateText: "Active", remaining: 0) == "Active")
    }

    @Test func aTimersDurationIsAClock() {
        #expect(TimerRules.duration(attributes: ["duration": "0:30:00"]) == 1800)
        #expect(TimerRules.duration(attributes: [:]) == nil)
        #expect(TimerRules.durationText(seconds: 1800) == "0:30:00")
        #expect(TimerRules.durationText(seconds: 3725) == "1:02:05")
        #expect(TimerRules.durationText(seconds: -4) == "0:00:00")
    }

    // MARK: - Scripts

    @Test func aScriptSaysHowManyRunsAreGoing() {
        let idle = ScriptRules(attributes: ["mode": "single"])
        #expect(idle.activity == .idle)
        #expect(!idle.canCancel)
        #expect(!idle.cancelsAll)

        let single = ScriptRules(attributes: ["mode": "single", "current": 1])
        #expect(single.activity == .running)
        #expect(single.canCancel)
        #expect(single.queued == nil)

        let parallel = ScriptRules(attributes: ["mode": "parallel", "current": 3])
        #expect(parallel.activity == .runningParallel(count: 3))
        #expect(parallel.cancelsAll)
        #expect(ScriptRules(attributes: ["mode": "parallel", "current": 1]).activity == .running)

        let queued = ScriptRules(attributes: ["mode": "queued", "current": 3])
        #expect(queued.activity == .running)
        #expect(queued.queued == 2)
        #expect(queued.cancelsAll)
    }

    @Test func aScriptKnowsWhenItLastRan() {
        let script = ScriptRules(attributes: ["last_triggered": "2026-12-17T08:00:00+00:00"])
        #expect(script.lastTriggered == ISO8601DateFormatter().date(from: "2026-12-17T08:00:00Z"))
        #expect(ScriptRules(attributes: [:]).lastTriggered == nil)
    }

    // MARK: - Counters

    @Test func aCounterStopsAtItsEnds() {
        let limits: [String: Any] = ["minimum": 0, "maximum": 10]
        #expect(CounterRules.canIncrement(state: "3", attributes: limits))
        #expect(CounterRules.canDecrement(state: "3", attributes: limits))
        #expect(!CounterRules.canIncrement(state: "10", attributes: limits))
        #expect(!CounterRules.canDecrement(state: "0", attributes: limits))
        // One with no ends goes on either way, one that cannot be reached neither.
        #expect(CounterRules.canIncrement(state: "10", attributes: [:]))
        #expect(!CounterRules.canIncrement(state: "unavailable", attributes: [:]))
        #expect(!CounterRules.canDecrement(state: "unavailable", attributes: limits))
    }

    // MARK: - The sun

    @Test func theSunsNextMomentComesFirst() {
        let moments = SunRules.moments(attributes: [
            "next_rising": "2026-12-18T07:46:00+00:00", "next_setting": "2026-12-17T15:27:00+00:00",
        ])
        #expect(moments.map(\.moment) == [.setting, .rising])
        #expect(SunRules.moments(attributes: ["next_rising": "2026-12-18T07:46:00+00:00"]).map(\.moment) == [.rising])
        #expect(SunRules.moments(attributes: [:]).isEmpty)
        #expect(SunRules.Moment.allCases.map(\.attribute) == ["next_rising", "next_setting"])
    }
}
