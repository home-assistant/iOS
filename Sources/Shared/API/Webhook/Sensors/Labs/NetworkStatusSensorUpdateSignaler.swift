#if os(iOS)
import Foundation

final class NetworkStatusSensorUpdateSignaler: NotificationSensorUpdateSignaler, SensorProviderUpdateSignaler {
    init(signal: @escaping () -> Void) {
        super.init(
            signal: signal,
            relatedSensorsIds: [.lowDataMode, .expensiveNetwork, .vpn, .localIPAddress],
            // Joining or leaving a network, a VPN coming up and an address changing all change the path.
            notificationNames: [NetworkPathMonitor.didChangeNotification]
        )
    }

    override func willStartObserving() {
        // The monitor only posts once it has been started, which the first read does.
        _ = Current.systemStatus.networkPath()
    }
}
#endif
