#if os(iOS) && !targetEnvironment(macCatalyst)
import Foundation
import MediaPlayer

final class NowPlayingSensorUpdateSignaler: NotificationSensorUpdateSignaler, SensorProviderUpdateSignaler {
    init(signal: @escaping () -> Void) {
        super.init(
            signal: signal,
            relatedSensorsIds: [.nowPlaying],
            notificationNames: [
                .MPMusicPlayerControllerNowPlayingItemDidChange,
                .MPMusicPlayerControllerPlaybackStateDidChange,
            ]
        )
    }

    override func willStartObserving() {
        DispatchQueue.main.async {
            MPMusicPlayerController.systemMusicPlayer.beginGeneratingPlaybackNotifications()
        }
    }

    override func didStopObserving() {
        DispatchQueue.main.async {
            MPMusicPlayerController.systemMusicPlayer.endGeneratingPlaybackNotifications()
        }
    }
}
#endif
