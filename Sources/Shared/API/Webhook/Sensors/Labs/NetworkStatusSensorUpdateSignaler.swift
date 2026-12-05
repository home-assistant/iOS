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

    override func sender(of name: Notification.Name) -> AnyObject? {
        Current.systemStatus.networkPathMonitor
    }

    override func didStartObserving() {
        // The monitor only posts once it has been started, which the first read does, and only on a
        // change: a path it had already evaluated before anything listened is replayed here, since the
        // read that started it may have come back empty.
        if Current.systemStatus.networkPath() != nil {
            signal()
        }
    }
}
#endif
