import AVFoundation
@testable import HomeAssistant
@testable import Shared
import Testing

@MainActor
struct CameraHLSPlaybackRecoveryTests {
    private final class Recorder {
        var resumed: [AVPlayer] = []
    }

    private let recorder = Recorder()
    private let player = AVPlayer()

    private func makeRecovery(delay: TimeInterval = 0.01) -> CameraHLSPlaybackRecovery {
        CameraHLSPlaybackRecovery(delay: delay) { [recorder] in recorder.resumed.append($0) }
    }

    private func waitUntil(timeout: TimeInterval = 30, _ condition: () -> Bool) async -> Bool {
        let deadline = Date().addingTimeInterval(timeout)
        while !condition(), Date() < deadline {
            try? await Task.sleep(for: .milliseconds(10))
        }
        return condition()
    }

    /// Long enough for a resume that should not happen to have happened.
    private func settle() async {
        try? await Task.sleep(for: .milliseconds(300))
    }

    @Test func aStreamThatNeverPlayedIsLeftAlone() async {
        let recovery = makeRecovery()

        recovery.timeControlChanged(to: .paused, of: player)
        recovery.sceneActiveChanged(to: true, player: player)
        await settle()

        #expect(recorder.resumed.isEmpty)
    }

    @Test func aStreamThatPausesAfterPlayingIsResumed() async {
        let recovery = makeRecovery()

        recovery.timeControlChanged(to: .playing, of: player)
        recovery.timeControlChanged(to: .waitingToPlayAtSpecifiedRate, of: player)
        recovery.timeControlChanged(to: .paused, of: player)
        recovery.timeControlChanged(to: .paused, of: player)

        let resumed = await waitUntil { !recorder.resumed.isEmpty }
        #expect(resumed)
        await settle()
        #expect(recorder.resumed.count == 1)
        #expect(recorder.resumed.first === player)
    }

    @Test func aStreamThatPlaysAgainByItselfIsNotResumed() async {
        let recovery = makeRecovery(delay: 0.1)

        recovery.timeControlChanged(to: .playing, of: player)
        recovery.timeControlChanged(to: .paused, of: player)
        recovery.timeControlChanged(to: .playing, of: player)
        await settle()

        #expect(recorder.resumed.isEmpty)
    }

    @Test func aPlayerAlreadyPlayingWhenTheDelayEndsIsNotResumed() async {
        let recovery = makeRecovery(delay: 0.1)

        recovery.timeControlChanged(to: .playing, of: player)
        recovery.timeControlChanged(to: .paused, of: player)
        player.play()
        defer { player.pause() }
        let isWaiting = await waitUntil { player.timeControlStatus != .paused }
        #expect(isWaiting)
        await settle()

        #expect(recorder.resumed.isEmpty)
    }

    @Test func aStreamPausedInTheBackgroundWaitsForTheSceneToComeBack() async {
        let recovery = makeRecovery()
        recovery.timeControlChanged(to: .playing, of: player)

        recovery.sceneActiveChanged(to: false, player: player)
        recovery.timeControlChanged(to: .paused, of: player)
        await settle()
        #expect(recorder.resumed.isEmpty)

        recovery.sceneActiveChanged(to: true, player: nil)
        #expect(recorder.resumed.isEmpty)

        recovery.sceneActiveChanged(to: true, player: player)
        #expect(recorder.resumed.count == 1)
    }

    @Test func aStoppedStreamIsNotResumed() async {
        let recovery = makeRecovery(delay: 0.1)
        recovery.timeControlChanged(to: .playing, of: player)
        recovery.timeControlChanged(to: .paused, of: player)

        recovery.stop()
        recovery.timeControlChanged(to: .paused, of: player)
        recovery.sceneActiveChanged(to: true, player: player)
        await settle()

        #expect(recorder.resumed.isEmpty)
    }

    @Test func aNewStreamStartsOver() async {
        let recovery = makeRecovery()
        recovery.timeControlChanged(to: .playing, of: player)
        recovery.stop()

        recovery.begin()
        recovery.timeControlChanged(to: .paused, of: player)
        await settle()
        #expect(recorder.resumed.isEmpty)

        recovery.timeControlChanged(to: .playing, of: player)
        recovery.timeControlChanged(to: .paused, of: player)
        let resumed = await waitUntil { recorder.resumed.count == 1 }
        #expect(resumed)
    }

    @Test func aStreamThatKeepsPausingIsGivenUpOn() async {
        let recovery = makeRecovery()
        recovery.timeControlChanged(to: .playing, of: player)

        for attempt in 1 ... CameraHLSPlaybackRecovery.maxAttempts {
            recovery.timeControlChanged(to: .paused, of: player)
            let resumed = await waitUntil { recorder.resumed.count == attempt }
            guard resumed else {
                Issue.record("Attempt \(attempt) never resumed the stream")
                return
            }
        }

        recovery.timeControlChanged(to: .paused, of: player)
        await settle()
        #expect(recorder.resumed.count == CameraHLSPlaybackRecovery.maxAttempts)

        recovery.timeControlChanged(to: .playing, of: player)
        recovery.timeControlChanged(to: .paused, of: player)
        let resumedAgain = await waitUntil { recorder.resumed.count == CameraHLSPlaybackRecovery.maxAttempts + 1 }
        #expect(resumedAgain)
    }

    @Test func resumingPlaysFromTheLiveEdge() async {
        let player = AVPlayer()
        defer { player.pause() }

        CameraHLSPlaybackRecovery.resumeAtLiveEdge(player)

        let isPlaying = await waitUntil { player.timeControlStatus != .paused }
        #expect(isPlaying)
    }

    @Test func aRecoveryGivenNoResumeOfItsOwnResumesAtTheLiveEdge() async {
        let player = AVPlayer()
        defer { player.pause() }
        let recovery = CameraHLSPlaybackRecovery(delay: 0.01)

        recovery.timeControlChanged(to: .playing, of: player)
        recovery.sceneActiveChanged(to: true, player: player)

        let isPlaying = await waitUntil { player.timeControlStatus != .paused }
        #expect(isPlaying)
    }
}
