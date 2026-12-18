import Foundation
@testable import HAVocabulary
import Testing

/// A domain is the part of an entity id before the dot, spelled the way the server spells it.
struct DomainTests {
    @Test(arguments: [
        ("light.kitchen", Domain.light),
        ("binary_sensor.front_door", .binarySensor),
        ("alarm_control_panel.home", .alarmControlPanel),
        ("input_datetime.wake_up", .inputDatetime),
        ("datetime.next_alarm", .dateTime),
        ("timer_list.kitchen", .timerList),
        ("switch.coffee", .switch),
    ])
    func aDomainIsReadFromTheEntityId(entityId: String, domain: Domain) {
        #expect(Domain(entityId: entityId) == domain)
    }

    @Test func onlyThePartBeforeTheFirstDotCounts() {
        #expect(Domain(entityId: "sensor.outside.temperature") == .sensor)
        #expect(Domain(entityId: "light") == .light)
    }

    @Test(arguments: ["", ".kitchen", "Light.kitchen", "lights.kitchen", "binary-sensor.door"])
    func anIdWithoutAKnownDomainHasNone(entityId: String) {
        #expect(Domain(entityId: entityId) == nil)
    }

    @Test func everyRawValueIsTheServersSnakeCase() {
        for domain in Domain.allCases {
            #expect(domain.rawValue.allSatisfy { $0.isLowercase || $0 == "_" }, "\(domain)")
            #expect(Domain(rawValue: domain.rawValue) == domain)
        }
    }

    @Test func noTwoDomainsShareARawValue() {
        #expect(Set(Domain.allCases.map(\.rawValue)).count == Domain.allCases.count)
    }

    @Test func multiWordDomainsAreSpelledWithUnderscores() {
        #expect(Domain.inputBoolean.rawValue == "input_boolean")
        #expect(Domain.mediaPlayer.rawValue == "media_player")
        #expect(Domain.deviceTracker.rawValue == "device_tracker")
        #expect(Domain.waterHeater.rawValue == "water_heater")
        #expect(Domain.assistSatellite.rawValue == "assist_satellite")
        #expect(Domain.imageProcessing.rawValue == "image_processing")
        // `datetime` is one word on the server, unlike `input_datetime`.
        #expect(Domain.dateTime.rawValue == "datetime")
    }

    @Test func aStateDecodesFromTheServersString() throws {
        let states = try JSONDecoder().decode([Domain.State].self, from: Data(#"["on","jammed","unavailable"]"#.utf8))
        #expect(states == [.on, .jammed, .unavailable])
    }

    @Test func aStateThisListDoesNotNameDecodesAsUnknown() throws {
        let states = try JSONDecoder().decode([Domain.State].self, from: Data(#"["on","heat_cool","open"]"#.utf8))
        #expect(states == [.on, .unknown, .open])
    }

    @Test func aStateEncodesAsItsRawValue() throws {
        let data = try JSONEncoder().encode([Domain.State.unlocked, .closing])
        #expect(String(decoding: data, as: UTF8.self) == #"["unlocked","closing"]"#)
    }
}
