#if os(iOS) && !targetEnvironment(macCatalyst)
import AVFoundation
import Foundation
import PromiseKit

/// Whether the phone is connected to CarPlay, and the name of the device audio is playing on, such as
/// a pair of headphones or a car.
final class AudioRouteSensor: SensorProvider {
    let request: SensorProviderRequest
    init(request: SensorProviderRequest) {
        self.request = request
    }

    func sensors() -> Promise<[WebhookSensor]> {
        let _: AudioRouteSensorUpdateSignaler = request.dependencies.updateSignaler(for: self)
        let status = Current.systemStatus
        let outputs = status.audioOutputs()
        // The app's own CarPlay scene is the surest sign, but only exists once the app was opened on
        // the car's screen. A car's audio port is only ever CarPlay, though a call routed to the phone
        // or headphones takes it away while the car stays connected.
        let isCarPlay = status.isCarPlaySceneConnected() || outputs.contains { $0.portType == .carAudio }

        return .value([
            with(WebhookSensor(
                name: "CarPlay",
                uniqueID: WebhookSensorId.carPlay.rawValue,
                icon: "mdi:car",
                state: isCarPlay
            )) {
                $0.Type = "binary_sensor"
                $0.DeviceClass = .connectivity
            },
            with(WebhookSensor(
                name: "Audio Output Device",
                uniqueID: WebhookSensorId.audioOutputDevice.rawValue,
                icon: Self.icon(for: outputs.first?.portType),
                state: outputs.map(\.name).joined(separator: ", ")
            )) {
                $0.Attributes = ["Is Bluetooth": outputs.contains { Self.bluetoothPorts.contains($0.portType) }]
            },
        ])
    }

    private static let bluetoothPorts: Set<AVAudioSession.Port> = [.bluetoothA2DP, .bluetoothHFP, .bluetoothLE]

    private static func icon(for port: AVAudioSession.Port?) -> String {
        switch port {
        case .some(.carAudio): return "mdi:car"
        case .some(.headphones): return "mdi:headphones"
        case let .some(port) where bluetoothPorts.contains(port): return "mdi:headphones-bluetooth"
        case .some(.airPlay): return "mdi:cast-audio"
        default: return "mdi:speaker"
        }
    }
}
#endif
