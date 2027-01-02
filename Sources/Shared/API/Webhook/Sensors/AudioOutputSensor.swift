import AVFoundation
import Combine
#if os(macOS)
import CoreAudio
#endif
import Foundation
import HAKit
import Intents
import PromiseKit

#if os(iOS)
final class iOSAudioOutputSensorUpdateSignaler: BaseSensorUpdateSignaler, SensorProviderUpdateSignaler {
    /// Activating or deactivating an audio session (Assist recording, TTS playback, a camera stream)
    /// fires several route changes in a row, and each signal costs a full sensor update, so wait for
    /// the route to settle and send one.
    private static let routeChangeDebounce: DispatchQueue.SchedulerTimeType.Stride = .milliseconds(500)

    private var cancellables: Set<AnyCancellable> = []
    private let signal: () -> Void
    private let notificationCenter: NotificationCenter

    convenience init(signal: @escaping () -> Void) {
        self.init(signal: signal, notificationCenter: .default)
    }

    init(signal: @escaping () -> Void, notificationCenter: NotificationCenter) {
        self.signal = signal
        self.notificationCenter = notificationCenter
        super.init(relatedSensorsIds: [
            .iPhoneAudioOutput,
        ])
    }

    override func observe() {
        super.observe()
        #if !os(macOS)
        guard !isObserving else { return }
        notificationCenter.publisher(for: AVAudioSession.routeChangeNotification)
            .debounce(for: Self.routeChangeDebounce, scheduler: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.signal()
            }
            .store(in: &cancellables)
        isObserving = true
        #endif
    }

    override func stopObserving() {
        super.stopObserving()
        guard isObserving else { return }
        cancellables.forEach { $0.cancel() }
        cancellables.removeAll()
        isObserving = false
    }
}
#endif

#if os(macOS)
final class MacAudioOutputSensorUpdateSignaler: BaseSensorUpdateSignaler, SensorProviderUpdateSignaler {
    private let signal: () -> Void

    init(signal: @escaping () -> Void) {
        self.signal = signal
        super.init(relatedSensorsIds: [
            .iPhoneAudioOutput,
        ])
    }

    override func observe() {
        super.observe()
        guard !isObserving else { return }
        let status = HACoreAudioProperty<AudioDeviceID>.defaultOutputDevice.addListener(
            objectID: UInt32(kAudioObjectSystemObject)
        ) { [weak self] in
            self?.signal()
        }
        Current.Log.info("added default output device observer: \(status)")
        isObserving = true
    }
}
#endif

/// iOS AudioOutputSensor
final class AudioOutputSensor: SensorProvider {
    let request: SensorProviderRequest
    init(request: SensorProviderRequest) {
        self.request = request
    }

    func sensors() -> Promise<[WebhookSensor]> {
        var sensors: [WebhookSensor] = []
        #if os(iOS)
        let audioOutput = getAudioOutput().compactMap(\.type).joined(separator: ", ")
        sensors.append(.init(
            name: "Audio Output",
            uniqueID: WebhookSensorId.iPhoneAudioOutput.rawValue,
            icon: "mdi:volume-high",
            state: audioOutput
        ))
        #elseif os(macOS)
        sensors.append(.init(
            name: "Audio Output",
            uniqueID: WebhookSensorId.iPhoneAudioOutput.rawValue,
            icon: "mdi:volume-high",
            state: getDefaultOutput() ?? "unavailable"
        ))
        #endif
        return .value(sensors)
    }

    #if os(macOS)
    private func getDefaultOutput() -> String? {
        let _: MacAudioOutputSensorUpdateSignaler = request.dependencies.updateSignaler(for: self)
        return HACoreAudioObjectSystem().defaultOutputDevice?.transportTypeName
    }
    #endif

    #if os(iOS)
    private func getAudioOutput() -> [AudioOutput] {
        let outputs = AVAudioSession.sharedInstance().currentRoute.outputs

        // Set up our observer
        let _: iOSAudioOutputSensorUpdateSignaler = request.dependencies.updateSignaler(for: self)

        return outputs.map { output in
            var audioOutput = AudioOutput(identifier: nil, display: "\(output.portName)")
            audioOutput.type = Self.typeName(for: output.portType)
            return audioOutput
        }
    }

    static func typeName(for port: AVAudioSession.Port) -> String {
        switch port {
        case .airPlay:
            return "AirPlay"
        case .bluetoothA2DP:
            return "Bluetooth A2DP"
        case .bluetoothHFP:
            return "Bluetooth HFP"
        case .bluetoothLE:
            return "Bluetooth LE"
        case .builtInMic:
            return "Built-in Mic"
        case .builtInReceiver:
            return "Built-in Receiver"
        case .builtInSpeaker:
            return "Built-in Speaker"
        case .carAudio:
            // Car Audio is always CarPlay https://bignerdranch.com/blog/detecting-caraudio/
            return "CarPlay"
        case .HDMI:
            return "HDMI"
        case .headphones:
            return "Headphones"
        case .headsetMic:
            return "Headset Mic"
        case .lineIn:
            return "Line In"
        case .lineOut:
            return "Line Out"
        case .usbAudio:
            return "Usb Audio"
        default:
            return "Unknown"
        }
    }
    #endif
}

struct AudioOutput {
    var identifier: String?
    var display: String
    var type: String?
}
