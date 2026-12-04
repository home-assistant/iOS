#if os(iOS) && !targetEnvironment(macCatalyst)
import Foundation
import PromiseKit

/// What the Music app is playing. iOS does not let an app see what other apps play.
final class NowPlayingSensor: SensorProvider {
    static let name = "Now Playing"

    let request: SensorProviderRequest
    init(request: SensorProviderRequest) {
        self.request = request
    }

    func sensors() -> Promise<[WebhookSensor]> {
        let status = Current.systemStatus
        guard Current.sensors.isEnabledForAnyServer(uniqueID: WebhookSensorId.nowPlaying.rawValue),
              status.isMediaLibraryAuthorized() else {
            return .value([WebhookSensor(
                awaitingPermissionNamed: Self.name,
                uniqueID: WebhookSensorId.nowPlaying.rawValue
            )])
        }

        let _: NowPlayingSensorUpdateSignaler = request.dependencies.updateSignaler(for: self)
        return DispatchQueue.main.async(.promise) {
            let item = status.nowPlaying()
            return [with(WebhookSensor(
                name: Self.name,
                uniqueID: WebhookSensorId.nowPlaying.rawValue,
                icon: item.playbackState == "playing" ? "mdi:music" : "mdi:music-off",
                state: item.playbackState
            )) {
                var attributes = [String: Any]()
                attributes["Title"] = item.title
                attributes["Artist"] = item.artist
                attributes["Album"] = item.album
                attributes["Duration"] = item.duration.map { Int($0.rounded()) }
                $0.Attributes = attributes
            }]
        }
    }
}
#endif
