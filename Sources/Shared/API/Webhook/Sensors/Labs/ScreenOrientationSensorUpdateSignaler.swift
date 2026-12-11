#if os(iOS) && !targetEnvironment(macCatalyst)
import Foundation
import UIKit

final class ScreenOrientationSensorUpdateSignaler: NotificationSensorUpdateSignaler, SensorProviderUpdateSignaler {
    init(signal: @escaping () -> Void) {
        super.init(
            signal: signal,
            relatedSensorsIds: [.screenOrientation],
            notificationNames: [UIDevice.orientationDidChangeNotification]
        )
    }

    override func willStartObserving() {
        DispatchQueue.main.async {
            UIDevice.current.beginGeneratingDeviceOrientationNotifications()
        }
    }

    override func didStopObserving() {
        DispatchQueue.main.async {
            UIDevice.current.endGeneratingDeviceOrientationNotifications()
        }
    }
}
#endif
