import AVFoundation
import Foundation
@testable import HomeAssistant
import Testing

/// The tones are synthesized rather than bundled: these check the generated WAV data, its cache,
/// and that delegate callbacks for a player the tone player no longer owns are ignored. Playback
/// itself goes to the audio output and is left to the device.
struct CarPlayAssistTonePlayerTests {
    private func uint32(_ data: Data, at offset: Int) -> UInt32 {
        data.subdata(in: offset ..< offset + 4).withUnsafeBytes { $0.loadUnaligned(as: UInt32.self) }
    }

    @Test(arguments: [CarPlayAssistTonePlayer.Tone.startRecording, .processing, .error])
    func everyToneIsAPlayableMonoWAV(tone: CarPlayAssistTonePlayer.Tone) throws {
        let data = CarPlayAssistTonePlayer().toneData(for: tone)

        #expect(String(decoding: data.prefix(4), as: UTF8.self) == "RIFF")
        #expect(String(decoding: data.subdata(in: 8 ..< 12), as: UTF8.self) == "WAVE")
        #expect(String(decoding: data.subdata(in: 36 ..< 40), as: UTF8.self) == "data")
        #expect(uint32(data, at: 4) == UInt32(data.count - 8))
        #expect(uint32(data, at: 24) == 44100)
        let duration = CarPlayAssistTonePlayer.segments(for: tone).map(\.duration).reduce(0, +)
        #expect(uint32(data, at: 40) == UInt32(data.count - 44))

        let player = try CarPlayAssistTonePlayer.makeWAVPlayer(data: data)
        #expect(abs(player.duration - duration) < 0.01)
    }

    @Test func theTwoChimesMirrorEachOther() {
        let start = CarPlayAssistTonePlayer.segments(for: .startRecording).map(\.frequency)
        let processing = CarPlayAssistTonePlayer.segments(for: .processing).map(\.frequency)

        #expect(start == processing.reversed())
        #expect(CarPlayAssistTonePlayer.segments(for: .error).contains { $0.frequency == 0 })
    }

    /// A silent segment is all zero samples.
    @Test func aSilentSegmentIsSilence() {
        let data = CarPlayAssistTonePlayer.makeWAVData(segments: [.init(frequency: 0, duration: 0.01)])

        #expect(data.count == 44 + 441 * 2)
        #expect(data.dropFirst(44).allSatisfy { $0 == 0 })
    }

    @Test func toneDataIsCachedPerTone() {
        let sut = CarPlayAssistTonePlayer()

        #expect(sut.toneData(for: .error) == sut.toneData(for: .error))
        #expect(sut.toneData(for: .error) != sut.toneData(for: .processing))
    }

    /// Callbacks from a player that is not (or no longer) the current one never fire a completion.
    @Test func callbacksFromAForeignPlayerAreIgnored() throws {
        let sut = CarPlayAssistTonePlayer()
        let foreign = try AVAudioPlayer(data: sut.toneData(for: .processing), fileTypeHint: AVFileType.wav.rawValue)

        sut.audioPlayerDidFinishPlaying(foreign, successfully: true)
        sut.audioPlayerDecodeErrorDidOccur(foreign, error: nil)
        sut.audioPlayerDecodeErrorDidOccur(foreign, error: NSError(domain: "test", code: 1))
        sut.stop()
        // The delegate hops onto the player's queue; a stop() after it drains that queue.
        sut.stop()
    }

    // MARK: - Playback bookkeeping

    private final class Completions: @unchecked Sendable {
        private let lock = NSLock()
        private var value = 0

        func increment() {
            lock.lock(); defer { lock.unlock() }
            value += 1
        }

        var count: Int {
            lock.lock(); defer { lock.unlock() }
            return value
        }
    }

    private struct PlayerCreationFailed: Error {}

    private func waitUntil(_ condition: () -> Bool) async throws {
        let deadline = Date().addingTimeInterval(30)
        while !condition(), Date() < deadline {
            try await Task.sleep(for: .milliseconds(10))
        }
    }

    /// Builds a tone player whose players are stubs, recording each one it creates.
    private func makeSUT(playResult: Bool = true) -> (CarPlayAssistTonePlayer, () -> [StubToneAudioPlayer]) {
        let lock = NSLock()
        var created: [StubToneAudioPlayer] = []
        let sut = CarPlayAssistTonePlayer(makePlayer: { data in
            let player = try StubToneAudioPlayer(data: data, fileTypeHint: AVFileType.wav.rawValue)
            player.playResult = playResult
            lock.lock(); created.append(player); lock.unlock()
            return player
        })
        return (sut, { lock.lock(); defer { lock.unlock() }; return created })
    }

    @MainActor
    @Test func playStartsThePlayerAndCompletesWhenItFinishes() async throws {
        let (sut, players) = makeSUT()
        let completions = Completions()

        sut.play(.startRecording) { completions.increment() }
        let player = try #require(players().first)
        #expect(player.playCount == 1)
        #expect(player.delegate === sut)
        #expect(completions.count == 0)

        sut.audioPlayerDidFinishPlaying(player, successfully: true)
        try await waitUntil { completions.count == 1 }
        #expect(completions.count == 1)

        // The finished player is released, so a late callback from it does not complete twice.
        sut.audioPlayerDidFinishPlaying(player, successfully: true)
        sut.stop()
        #expect(completions.count == 1)
    }

    @MainActor
    @Test func aDecodeErrorCompletesThePlayback() async throws {
        let (sut, players) = makeSUT()
        let completions = Completions()

        sut.play(.error) { completions.increment() }
        let player = try #require(players().first)
        sut.audioPlayerDecodeErrorDidOccur(player, error: NSError(domain: "test", code: 1))

        try await waitUntil { completions.count == 1 }
        #expect(completions.count == 1)
    }

    @Test func aPlayerThatDoesNotStartCompletesImmediately() throws {
        let (sut, players) = makeSUT(playResult: false)
        let completions = Completions()

        sut.play(.processing) { completions.increment() }

        let player = try #require(players().first)
        #expect(player.playCount == 1)
        #expect(completions.count == 1)
    }

    @Test func aPlayerThatCannotBeCreatedCompletesImmediately() {
        let sut = CarPlayAssistTonePlayer(makePlayer: { _ in throw PlayerCreationFailed() })
        let completions = Completions()

        sut.play(.processing) { completions.increment() }

        #expect(completions.count == 1)
    }

    @MainActor
    @Test func playingAgainStopsThePreviousToneWithoutCompletingIt() async throws {
        let (sut, players) = makeSUT()
        let completions = Completions()

        sut.play(.startRecording) { completions.increment() }
        sut.play(.processing)
        let created = players()
        try #require(created.count == 2)
        #expect(created[0].stopCount == 1)

        // The replaced player's callback is ignored; the new one finishes without a completion.
        sut.audioPlayerDidFinishPlaying(created[0], successfully: true)
        sut.audioPlayerDidFinishPlaying(created[1], successfully: true)
        sut.stop()
        #expect(completions.count == 0)
    }

    @MainActor
    @Test func stopHaltsThePlayerAndDropsItsCompletion() async throws {
        let (sut, players) = makeSUT()
        let completions = Completions()

        sut.play(.startRecording) { completions.increment() }
        let player = try #require(players().first)
        sut.stop()

        #expect(player.stopCount == 1)
        sut.audioPlayerDidFinishPlaying(player, successfully: true)
        sut.stop()
        #expect(completions.count == 0)
    }
}
