#if os(iOS)
import EventKit
import Foundation

final class NextCalendarEventSensorUpdateSignaler: NotificationSensorUpdateSignaler, SensorProviderUpdateSignaler {
    init(signal: @escaping () -> Void) {
        super.init(
            signal: signal,
            relatedSensorsIds: [.nextCalendarEvent],
            notificationNames: [.EKEventStoreChanged]
        )
    }
}
#endif
