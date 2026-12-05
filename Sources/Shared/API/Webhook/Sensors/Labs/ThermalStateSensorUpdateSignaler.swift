#if os(iOS)
import Foundation

final class ThermalStateSensorUpdateSignaler: NotificationSensorUpdateSignaler, SensorProviderUpdateSignaler {
    init(signal: @escaping () -> Void) {
        super.init(
            signal: signal,
            relatedSensorsIds: [.thermalState],
            notificationNames: [ProcessInfo.thermalStateDidChangeNotification]
        )
    }
}
#endif
