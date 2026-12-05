import AudioToolbox
import Foundation
import WebRTC

/// Stands in for WebRTC's audio engine: hands out silence when the playout unit asks for audio and
/// counts how often it was asked.
final class FakeRTCAudioDeviceDelegate: NSObject, RTCAudioDeviceDelegate {
    private let lock = NSLock()
    private var playoutRequests = 0

    var playoutRequestCount: Int {
        lock.withLock { playoutRequests }
    }

    var deliverRecordedData: RTCAudioDeviceDeliverRecordedDataBlock {
        { _, _, _, _, _, _, _ in noErr }
    }

    var preferredInputSampleRate: Double { 48000 }
    var preferredInputIOBufferDuration: TimeInterval { 0.01 }
    var preferredOutputSampleRate: Double { 48000 }
    var preferredOutputIOBufferDuration: TimeInterval { 0.01 }

    var getPlayoutData: RTCAudioDeviceGetPlayoutDataBlock {
        { [weak self] _, _, _, _, outputData in
            self?.lock.withLock { self?.playoutRequests += 1 }
            let buffers = UnsafeMutableAudioBufferListPointer(outputData)
            for buffer in buffers {
                if let data = buffer.mData {
                    memset(data, 0, Int(buffer.mDataByteSize))
                }
            }
            return noErr
        }
    }

    func notifyAudioInputParametersChange() {}
    func notifyAudioOutputParametersChange() {}
    func notifyAudioInputInterrupted() {}
    func notifyAudioOutputInterrupted() {}

    func dispatchAsync(_ block: @escaping () -> Void) {
        DispatchQueue.main.async(execute: block)
    }

    func dispatchSync(_ block: () -> Void) {
        block()
    }
}
