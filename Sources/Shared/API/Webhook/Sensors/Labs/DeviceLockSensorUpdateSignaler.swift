#if os(iOS) && !targetEnvironment(macCatalyst)
import Foundation
import UIKit

final class DeviceLockSensorUpdateSignaler: NotificationSensorUpdateSignaler, SensorProviderUpdateSignaler {
    init(signal: @escaping () -> Void) {
        super.init(
            signal: signal,
            relatedSensorsIds: [.deviceLocked],
            notificationNames: [
                UIApplication.protectedDataDidBecomeAvailableNotification,
                UIApplication.protectedDataWillBecomeUnavailableNotification,
            ]
        )
    }
}
#endif
