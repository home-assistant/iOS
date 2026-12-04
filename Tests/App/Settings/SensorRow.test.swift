@testable import HomeAssistant
@testable import Shared
import SwiftUI
import Testing

struct SensorRowTests {
    @MainActor
    @Test func testRowView() async throws {
        let view = List {
            SensorRow(
                sensor: WebhookSensor(
                    name: "Sensor 1",
                    uniqueID: "1",
                    icon: .abTestingIcon,
                    state: false,
                    unit: nil
                ),
                isEnabled: true
            )
        }
        assertLightDarkSnapshots(of: view)
    }

    @MainActor
    @Test func focusNameRowCarriesNoLabsLabel() async {
        let sensor = WebhookSensor(
            name: "Focus name",
            uniqueID: WebhookSensorId.focusName.rawValue,
            icon: .abTestingIcon,
            state: "Work",
            unit: nil
        )
        let driver = await SwiftUIScreenDriver.show(List { SensorRow(sensor: sensor, isEnabled: true) })
        defer { driver.close() }
        let labels = await driver.accessibilityLabels()
        let showsName = labels.contains { $0.contains("Focus name") }
        let showsLabsLabel = labels.contains { $0.contains("Labs") }
        #expect(showsName)
        #expect(!showsLabsLabel)
    }

    /// The badge belongs to the sensor rather than to its state, so it stays on the row whether the
    /// sensor is switched on or off.
    @MainActor
    @Test func testForegroundOnlyRowView() async throws {
        let view = List {
            SensorRow(sensor: Self.cameraMotionSensor(), isEnabled: true)
            SensorRow(sensor: Self.cameraMotionSensor(), isEnabled: false)
        }
        assertLightDarkSnapshots(of: view)
    }

    /// A long name wraps rather than squeezing the badge, which is what keeps the badge readable on
    /// the narrowest row the list can produce.
    @MainActor
    @Test func testForegroundOnlyRowViewWithLongName() async throws {
        let sensor = Self.cameraMotionSensor()
        sensor.Name = "Camera Motion Detected By The Front Facing Camera"
        let view = List {
            Toggle(isOn: .constant(true)) {
                SensorRow(sensor: sensor, isEnabled: true)
            }
        }
        assertLightDarkSnapshots(of: view)
    }

    /// A long state keeps the full width of the row to wrap into, with the badge on its own line
    /// below it rather than squeezing the state word by word.
    @MainActor
    @Test func testForegroundOnlyRowViewWithLongState() async throws {
        let sensor = Self.cameraMotionSensor()
        sensor.State = "Motion detected near the front door and the garage"
        let view = List {
            Toggle(isOn: .constant(true)) {
                SensorRow(sensor: sensor, isEnabled: true)
            }
        }
        assertLightDarkSnapshots(of: view)
    }

    /// The kiosk sensors keep reporting a value in the background, it just stops changing — the
    /// same badge, because reading a frozen value from Home Assistant is the same trap.
    @MainActor
    @Test func testKioskForegroundOnlyRowViews() async throws {
        let view = List {
            SensorRow(sensor: Self.kioskSensor(
                name: "Kiosk Brightness",
                id: .kioskBrightness,
                icon: "mdi:brightness-6",
                state: 65
            ), isEnabled: true)
            SensorRow(sensor: Self.kioskSensor(
                name: "Kiosk Volume",
                id: .kioskVolume,
                icon: "mdi:volume-high",
                state: 30
            ), isEnabled: true)
            SensorRow(sensor: Self.kioskSensor(
                name: "Kiosk Screensaver",
                id: .kioskScreensaver,
                icon: "mdi:sleep-off",
                state: false
            ), isEnabled: true)
        }
        assertLightDarkSnapshots(of: view)
    }

    /// The hinge sensors carry the same badge: nothing reports a hinge to an app that is not the
    /// one on screen.
    @MainActor
    @Test func testHingeForegroundOnlyRowViews() async throws {
        let view = List {
            SensorRow(sensor: WebhookSensor(
                name: "Hinge Angle",
                uniqueID: WebhookSensorId.hingeAngle.rawValue,
                icon: "mdi:angle-acute",
                state: 118.5,
                unit: "°"
            ), isEnabled: true)
            SensorRow(sensor: WebhookSensor(
                name: "Hinge Status",
                uniqueID: WebhookSensorId.hingeStatus.rawValue,
                icon: "mdi:book-open-outline",
                state: HingeStatus.partiallyOpen.rawValue
            ), isEnabled: true)
            SensorRow(sensor: WebhookSensor(
                name: "Pose",
                uniqueID: WebhookSensorId.devicePose.rawValue,
                icon: "mdi:laptop",
                state: DevicePose.laptop.rawValue
            ), isEnabled: true)
        }
        assertLightDarkSnapshots(of: view)
    }

    /// Labs sensors carry the Labs label beside their name, whether switched on or off.
    @MainActor
    @Test func testLabsRowViews() async throws {
        let view = List {
            SensorRow(sensor: Self.thermalStateSensor(), isEnabled: true)
            SensorRow(sensor: Self.thermalStateSensor(), isEnabled: false)
        }
        assertLightDarkSnapshots(of: view)
    }

    /// A long name wraps beside the label rather than pushing it off the row, and a Labs sensor that
    /// only reports in the foreground carries both.
    @MainActor
    @Test func testLabsRowViewWithLongNameAndForegroundBadge() async throws {
        let sensor = WebhookSensor(
            name: "Screen Orientation Of The App On This Device",
            uniqueID: WebhookSensorId.screenOrientation.rawValue,
            icon: "mdi:phone-rotate-portrait",
            state: "portrait"
        )
        let view = List {
            Toggle(isOn: .constant(true)) {
                SensorRow(sensor: sensor, isEnabled: true)
            }
        }
        assertLightDarkSnapshots(of: view)
    }

    private static func thermalStateSensor() -> WebhookSensor {
        WebhookSensor(
            name: "Thermal State",
            uniqueID: WebhookSensorId.thermalState.rawValue,
            icon: "mdi:thermometer",
            state: "nominal"
        )
    }

    private static func kioskSensor(
        name: String,
        id: WebhookSensorId,
        icon: String,
        state: Any
    ) -> WebhookSensor {
        WebhookSensor(name: name, uniqueID: id.rawValue, icon: icon, state: state)
    }

    private static func cameraMotionSensor() -> WebhookSensor {
        let sensor = WebhookSensor(
            name: "Camera Motion",
            uniqueID: WebhookSensorId.cameraMotion.rawValue,
            icon: "mdi:motion-sensor",
            deviceClass: .motion,
            state: false
        )
        sensor.Type = "binary_sensor"
        return sensor
    }
}
