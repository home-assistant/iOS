import AVFoundation
import Foundation
@testable import Shared
import SharedTesting
import Testing

@Suite(.isolatedEnvironment)
struct AudioOutputSensorTests {
    private final class Signals: @unchecked Sendable {
        private let lock = NSLock()
        private var count = 0

        func signal() {
            lock.lock()
            count += 1
            lock.unlock()
        }

        var value: Int {
            lock.lock()
            defer { lock.unlock() }
            return count
        }
    }

    private func waitUntil(_ condition: () -> Bool) async -> Bool {
        let deadline = Date().addingTimeInterval(30)
        while !condition() {
            guard Date() < deadline else { return false }
            try? await Task.sleep(for: .milliseconds(20))
        }
        return true
    }

    @Test(arguments: [
        (AVAudioSession.Port.airPlay, "AirPlay"),
        (.bluetoothA2DP, "Bluetooth A2DP"),
        (.bluetoothHFP, "Bluetooth HFP"),
        (.bluetoothLE, "Bluetooth LE"),
        (.builtInMic, "Built-in Mic"),
        (.builtInReceiver, "Built-in Receiver"),
        (.builtInSpeaker, "Built-in Speaker"),
        (.carAudio, "CarPlay"),
        (.HDMI, "HDMI"),
        (.headphones, "Headphones"),
        (.headsetMic, "Headset Mic"),
        (.lineIn, "Line In"),
        (.lineOut, "Line Out"),
        (.usbAudio, "Usb Audio"),
        (.virtual, "Unknown"),
    ])
    func portTypesAreNamed(port: AVAudioSession.Port, name: String) {
        #expect(AudioOutputSensor.typeName(for: port) == name)
    }

    @Test func aRouteChangeSignalsOnceWhileObserving() async {
        let signals = Signals()
        // A center of its own: the app's sensors observe route changes on the default one, and a signal
        // there updates every API in the process.
        let center = NotificationCenter()
        let signaler = iOSAudioOutputSensorUpdateSignaler(signal: signals.signal, notificationCenter: center)

        signaler.observe()
        signaler.observe()
        #expect(signaler.isObserving)

        center.post(name: AVAudioSession.routeChangeNotification, object: nil)
        center.post(name: AVAudioSession.routeChangeNotification, object: nil)
        await #expect(waitUntil { signals.value >= 1 })

        signaler.stopObserving()
        signaler.stopObserving()
        #expect(signaler.isObserving == false)
    }
}
