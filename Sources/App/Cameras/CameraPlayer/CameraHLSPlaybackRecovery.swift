import AVFoundation
import Shared

final class CameraHLSPlaybackRecovery {
    static let maxAttempts = 5

    private let delay: TimeInterval
    private let resume: (AVPlayer) -> Void
    private var hasStarted = false
    private var isSceneActive = true
    private var isStopped = false
    private var attempts = 0
    private var pending: Task<Void, Never>?

    init(
        delay: TimeInterval = 1,
        resume: @escaping (AVPlayer) -> Void = CameraHLSPlaybackRecovery.resumeAtLiveEdge
    ) {
        self.delay = delay
        self.resume = resume
    }

    static func resumeAtLiveEdge(_ player: AVPlayer) {
        player.seek(to: .positiveInfinity)
        player.play()
    }

    @MainActor
    func begin() {
        cancelPending()
        hasStarted = false
        isStopped = false
        attempts = 0
    }

    @MainActor
    func stop() {
        isStopped = true
        cancelPending()
    }

    @MainActor
    func timeControlChanged(to status: AVPlayer.TimeControlStatus, of player: AVPlayer) {
        switch status {
        case .playing:
            hasStarted = true
            attempts = 0
            cancelPending()
        case .paused:
            guard canResume, pending == nil else { return }
            Current.Log.info("HLS stream paused, resuming in \(delay)s")
            pending = Task { @MainActor [weak self, weak player, delay] in
                try? await Task.sleep(nanoseconds: UInt64(delay * 1_000_000_000))
                guard !Task.isCancelled, let self, let player else { return }
                pending = nil
                resumeIfPaused(player)
            }
        default:
            break
        }
    }

    @MainActor
    func sceneActiveChanged(to isActive: Bool, player: AVPlayer?) {
        isSceneActive = isActive
        cancelPending()
        guard isActive, let player else { return }
        attempts = 0
        resumeIfPaused(player)
    }

    private var canResume: Bool {
        hasStarted && isSceneActive && !isStopped && attempts < Self.maxAttempts
    }

    @MainActor
    private func resumeIfPaused(_ player: AVPlayer) {
        guard canResume, player.timeControlStatus == .paused else { return }
        attempts += 1
        Current.Log.info("Resuming paused HLS stream, attempt \(attempts)")
        resume(player)
    }

    private func cancelPending() {
        pending?.cancel()
        pending = nil
    }
}
