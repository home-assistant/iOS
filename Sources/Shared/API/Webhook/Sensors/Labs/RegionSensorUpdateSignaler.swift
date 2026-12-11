#if os(iOS)
import Foundation

final class RegionSensorUpdateSignaler: NotificationSensorUpdateSignaler, SensorProviderUpdateSignaler {
    init(signal: @escaping () -> Void) {
        super.init(
            signal: signal,
            relatedSensorsIds: [.timeZone, .locale],
            notificationNames: [.NSSystemTimeZoneDidChange, NSLocale.currentLocaleDidChangeNotification]
        )
    }
}
#endif
