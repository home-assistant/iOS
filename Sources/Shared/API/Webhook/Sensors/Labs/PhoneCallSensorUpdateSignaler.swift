#if os(iOS) && !targetEnvironment(macCatalyst)
import Foundation

final class PhoneCallSensorUpdateSignaler: NotificationSensorUpdateSignaler, SensorProviderUpdateSignaler {
    init(signal: @escaping () -> Void) {
        super.init(
            signal: signal,
            relatedSensorsIds: [.phoneCall],
            notificationNames: [PhoneCallObserver.didChangeNotification]
        )
    }

    override func sender(of name: Notification.Name) -> AnyObject? {
        Current.systemStatus.phoneCallObserver
    }

    override func willStartObserving() {
        // iOS only reports calls to an observer that exists.
        _ = Current.systemStatus.phoneCalls()
    }
}
#endif
