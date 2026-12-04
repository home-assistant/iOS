import Foundation

/// The sensors still in Labs: new, still settling, and marked with the Labs badge wherever they are
/// listed so a user who switches one on knows to expect rough edges.
public enum SensorLabs {
    /// Every sensor in Labs, Apple Health metrics included.
    public static let sensorIDs: Set<String> = {
        var ids: Set<String> = Set([
            WebhookSensorId.thermalState,
            .phoneCall,
            .lowDataMode,
            .expensiveNetwork,
            .vpn,
            .localIPAddress,
            .timeZone,
            .locale,
            .appearance,
            .screenOrientation,
            .carPlay,
            .audioOutputDevice,
            .appleWatch,
            .deviceLocked,
            .nowPlaying,
            .nextCalendarEvent,
        ].map(\.rawValue))
        #if os(iOS) && !targetEnvironment(macCatalyst)
        ids.formUnion(HealthKitMetric.labsMetrics.map(\.uniqueID))
        #endif
        return ids
    }()

    /// Whether the sensor is one of the Labs sensors, which the sensor lists mark with the Labs badge.
    public static func isLabs(uniqueID: String?) -> Bool {
        guard let uniqueID else { return false }
        return sensorIDs.contains(uniqueID)
    }

    /// Whether this build offers the Labs sensors at all.
    public static var isAvailable: Bool {
        // Labs sensors, limited to TestFlight builds while they mature.
        Current.isTestFlight
    }

    /// Whether this build lists, registers and reports the sensor: every sensor outside Labs, and the
    /// Labs ones only where `isAvailable` lets them through.
    public static func isOffered(uniqueID: String?) -> Bool {
        isAvailable || !isLabs(uniqueID: uniqueID)
    }
}
