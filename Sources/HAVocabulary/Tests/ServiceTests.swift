@testable import HAVocabulary
import Testing

/// An action is called by its name on the server, so a raw value is what reaches it.
struct ServiceTests {
    @Test func everyRawValueIsTheServersSnakeCase() {
        for service in Service.allCases {
            #expect(service.rawValue.allSatisfy { $0.isLowercase || $0.isNumber || $0 == "_" }, "\(service)")
            #expect(Service(rawValue: service.rawValue) == service)
        }
    }

    @Test func noTwoServicesShareARawValue() {
        #expect(Set(Service.allCases.map(\.rawValue)).count == Service.allCases.count)
    }

    @Test(arguments: [
        (Service.turnOn, "turn_on"),
        (.openCover, "open_cover"),
        (.setCoverTiltPosition, "set_cover_tilt_position"),
        (.setHvacMode, "set_hvac_mode"),
        (.setSwingHorizontalMode, "set_swing_horizontal_mode"),
        (.alarmArmCustomBypass, "alarm_arm_custom_bypass"),
        (.mediaPlayPause, "media_play_pause"),
        (.setDatetime, "set_datetime"),
        (.returnToBase, "return_to_base"),
        (.cleanArea, "clean_area"),
        (.dock, "dock"),
        (.oscillate, "oscillate"),
    ])
    func aServiceIsCalledByTheServersName(service: Service, name: String) {
        #expect(service.rawValue == name)
        #expect(Service(rawValue: name) == service)
    }

    @Test func aNameTheServerDoesNotHaveIsNoService() {
        #expect(Service(rawValue: "turnOn") == nil)
        #expect(Service(rawValue: "light.turn_on") == nil)
    }
}
