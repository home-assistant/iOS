import Foundation

/// The sensor device classes whose state is a moment in time, the frontend's
/// `SENSOR_TIMESTAMP_DEVICE_CLASSES` (`src/data/sensor.ts`).
public enum SensorTimestampDeviceClass: String, CaseIterable, Hashable, Sendable {
    /// A moment, read as how long ago or how far ahead it is.
    case timestamp
    /// The moment a device started, read as how long it has been running.
    case uptime

    /// Whether a device class is one of these.
    public static func contains(deviceClass: String?) -> Bool {
        deviceClass.flatMap(Self.init(rawValue:)) != nil
    }
}
