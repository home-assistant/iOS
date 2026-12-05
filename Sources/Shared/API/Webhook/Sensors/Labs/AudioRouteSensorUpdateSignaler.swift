#if os(iOS) && !targetEnvironment(macCatalyst)
import AVFoundation
import Foundation

final class AudioRouteSensorUpdateSignaler: NotificationSensorUpdateSignaler, SensorProviderUpdateSignaler {
    init(signal: @escaping () -> Void) {
        super.init(
            signal: signal,
            relatedSensorsIds: [.carPlay, .audioOutputDevice],
            notificationNames: [
                AVAudioSession.routeChangeNotification,
                SystemStatusWrapper.carPlaySceneDidChangeNotification,
            ]
        )
    }

    override func sender(of name: Notification.Name) -> AnyObject? {
        name == SystemStatusWrapper.carPlaySceneDidChangeNotification ? Current.systemStatus : nil
    }
}
#endif
