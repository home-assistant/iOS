import Foundation
@testable import Shared
import Testing

@Suite("Webhook sensor registration payload")
struct WebhookSensorRegistrationPayloadTests {
    private static let current = Version(major: 2026, minor: 11)
    private static let beforeNullMetadata = Version(major: 2023, minor: 1)

    @Test("A sensor without metadata registers each field as null")
    func sensorWithoutMetadataSendsNulls() {
        let sensor = WebhookSensor(name: "Activity", uniqueID: WebhookSensorId.activity.rawValue, state: "Walking")

        let payload = sensor.registrationPayload(serverVersion: Self.current)

        #expect(payload["device_class"] is NSNull)
        #expect(payload["unit_of_measurement"] is NSNull)
        #expect(payload["state_class"] is NSNull)
        #expect(payload["entity_category"] is NSNull)
    }

    @Test("Metadata the sensor has is sent as is")
    func sensorWithMetadataKeepsIt() {
        let sensor = WebhookSensor(
            name: "Pressure",
            uniqueID: WebhookSensorId.pressure.rawValue,
            icon: "mdi:gauge",
            deviceClass: .pressure,
            state: 1013.25,
            unit: "hPa"
        )
        sensor.StateClass = .measurement

        let payload = sensor.registrationPayload(serverVersion: Self.current)

        #expect(payload["device_class"] as? String == "pressure")
        #expect(payload["unit_of_measurement"] as? String == "hPa")
        #expect(payload["state_class"] as? String == "measurement")
    }

    @Test("A binary sensor never carries a unit or state class key")
    func binarySensorOmitsUnitAndStateClass() {
        let sensor = WebhookSensor(name: "Focus", uniqueID: WebhookSensorId.focus.rawValue, state: true)
        sensor.Type = "binary_sensor"

        let payload = sensor.registrationPayload(serverVersion: Self.current)

        #expect(payload["device_class"] is NSNull)
        #expect(payload["entity_category"] is NSNull)
        #expect(payload.keys.contains("unit_of_measurement") == false)
        #expect(payload.keys.contains("state_class") == false)
    }

    @Test("A server older than 2023.2 gets no nulls")
    func olderServerGetsNoNulls() {
        let sensor = WebhookSensor(name: "Activity", uniqueID: WebhookSensorId.activity.rawValue, state: "Walking")

        let payload = sensor.registrationPayload(serverVersion: Self.beforeNullMetadata)

        for key in ["device_class", "unit_of_measurement", "state_class", "entity_category"] {
            #expect(payload.keys.contains(key) == false, "\(key)")
        }
    }

    @Test("The payload still serializes as JSON")
    func payloadSerializesAsJSON() throws {
        let sensor = WebhookSensor(name: "Activity", uniqueID: WebhookSensorId.activity.rawValue, state: "Walking")

        let data = try JSONSerialization.data(withJSONObject: sensor.registrationPayload(serverVersion: Self.current))
        let object = try JSONSerialization.jsonObject(with: data)
        let decoded = try #require(object as? [String: Any])

        #expect(decoded["device_class"] is NSNull)
    }

    @Test("The unread hinge angle registers with its unit and state class")
    func unreadHingeAngleKeepsUnitAndStateClass() throws {
        let angle = try #require(HingeSensor.unreadSensors().first {
            $0.UniqueID == WebhookSensorId.hingeAngle.rawValue
        })

        let payload = angle.registrationPayload(serverVersion: Self.current)

        #expect(payload["unit_of_measurement"] as? String == "°")
        #expect(payload["state_class"] as? String == "measurement")
        #expect(payload["state"] as? String == "unavailable")
    }
}
