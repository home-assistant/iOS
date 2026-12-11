import AVFoundation
import Foundation
@testable import HomeAssistant
import Testing

/// Rendered speech is flattened to the little-endian 16-bit mono Wyoming carries, whatever sample
/// format the voice produced.
struct WyomingSpeechSynthesizerTests {
    private func samples(_ data: Data) -> [Int16] {
        data.withUnsafeBytes { Array($0.bindMemory(to: Int16.self)) }
    }

    private func buffer(_ format: AVAudioCommonFormat, channels: AVAudioChannelCount, interleaved: Bool) throws
        -> AVAudioPCMBuffer {
        let format = try #require(AVAudioFormat(
            commonFormat: format,
            sampleRate: 22050,
            channels: channels,
            interleaved: interleaved
        ))
        let buffer = try #require(AVAudioPCMBuffer(pcmFormat: format, frameCapacity: 3))
        buffer.frameLength = 3
        return buffer
    }

    @Test func integerSamplesAreCopied() throws {
        let buffer = try buffer(.pcmFormatInt16, channels: 1, interleaved: false)
        let channel = try #require(buffer.int16ChannelData?[0])
        for (index, value) in [Int16(100), -200, 300].enumerated() {
            channel[index] = value
        }

        #expect(samples(WyomingSpeechSynthesizer.int16Samples(from: buffer)) == [100, -200, 300])
    }

    /// An interleaved stereo voice keeps its first channel rather than doubling the frames.
    @Test func interleavedStereoKeepsTheFirstChannel() throws {
        let buffer = try buffer(.pcmFormatInt16, channels: 2, interleaved: true)
        let channel = try #require(buffer.int16ChannelData?[0])
        for (index, value) in [Int16(1), 9, 2, 9, 3, 9].enumerated() {
            channel[index] = value
        }

        #expect(samples(WyomingSpeechSynthesizer.int16Samples(from: buffer)) == [1, 2, 3])
    }

    @Test func floatSamplesAreScaledAndClamped() throws {
        let buffer = try buffer(.pcmFormatFloat32, channels: 1, interleaved: false)
        let channel = try #require(buffer.floatChannelData?[0])
        for (index, value) in [Float(0), 0.5, 2].enumerated() {
            channel[index] = value
        }

        #expect(samples(WyomingSpeechSynthesizer.int16Samples(from: buffer)) == [0, Int16.max / 2, Int16.max])
    }

    @Test func otherSampleFormatsGiveNoAudio() throws {
        let buffer = try buffer(.pcmFormatInt32, channels: 1, interleaved: false)

        #expect(WyomingSpeechSynthesizer.int16Samples(from: buffer).isEmpty)
    }
}
