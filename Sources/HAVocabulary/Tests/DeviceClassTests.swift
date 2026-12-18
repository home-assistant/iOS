@testable import HAVocabulary
import Testing

/// A device class is an entity's `device_class` attribute, which the server writes in snake case.
struct DeviceClassTests {
    @Test func everyRawValueIsTheServersSnakeCase() {
        for deviceClass in DeviceClass.allCases {
            #expect(
                deviceClass.rawValue.allSatisfy { $0.isLowercase || $0.isNumber || $0 == "_" },
                "\(deviceClass)"
            )
            #expect(DeviceClass(rawValue: deviceClass.rawValue) == deviceClass)
        }
    }

    @Test func noTwoDeviceClassesShareARawValue() {
        #expect(Set(DeviceClass.allCases.map(\.rawValue)).count == DeviceClass.allCases.count)
    }

    @Test(arguments: [
        ("garage_door", DeviceClass.garageDoor),
        ("battery_charging", .batteryCharging),
        ("carbon_monoxide", .carbonMonoxide),
        ("pm25", .pm25),
        ("volatile_organic_compounds_parts", .volatileOrganicCompoundsParts),
        ("enum", .enum),
        ("switch", .switch),
        ("unknown", .unknown),
    ])
    func aDeviceClassIsReadFromTheAttribute(attribute: String, deviceClass: DeviceClass) {
        #expect(DeviceClass(rawValue: attribute) == deviceClass)
    }

    @Test func aDeviceClassTheListDoesNotNameIsNone() {
        #expect(DeviceClass(rawValue: "garageDoor") == nil)
        #expect(DeviceClass(rawValue: "") == nil)
    }
}
