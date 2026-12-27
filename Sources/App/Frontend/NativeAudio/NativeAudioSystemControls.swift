import MediaPlayer
import Shared

@MainActor
final class NativeAudioSystemControls {
    private var targets: [(MPRemoteCommand, Any)] = []
    private let control: (NativeAudioRequest.Control) -> Void
    private let seek: (Double) -> Void

    init(control: @escaping (NativeAudioRequest.Control) -> Void, seek: @escaping (Double) -> Void) {
        self.control = control
        self.seek = seek
    }

    func activate() {
        guard targets.isEmpty else { return }
        let center = MPRemoteCommandCenter.shared()
        for (command, action) in [
            (center.playCommand, NativeAudioRequest.Control.resume),
            (center.pauseCommand, .pause), (center.stopCommand, .stop),
            (center.nextTrackCommand, .next), (center.previousTrackCommand, .previous),
        ] {
            let target = command.addTarget { [weak self] _ in
                Task { @MainActor in self?.control(action) }
                return .success
            }
            targets.append((command, target))
        }
        let target = center.changePlaybackPositionCommand.addTarget { [weak self] event in
            guard let event = event as? MPChangePlaybackPositionCommandEvent else { return .commandFailed }
            let position = event.positionTime
            Task { @MainActor in self?.seek(position) }
            return .success
        }
        targets.append((center.changePlaybackPositionCommand, target))
    }

    func update(
        entry: NativeAudioQueueItem?, position: Double, duration: Double?,
        playing: Bool, canNext: Bool, canPrevious: Bool
    ) {
        let center = MPRemoteCommandCenter.shared()
        center.nextTrackCommand.isEnabled = canNext
        center.previousTrackCommand.isEnabled = canPrevious
        center.changePlaybackPositionCommand.isEnabled = duration != nil
        guard let entry else {
            MPNowPlayingInfoCenter.default().nowPlayingInfo = nil
            return
        }
        var info: [String: Any] = [
            MPMediaItemPropertyTitle: entry.title,
            MPNowPlayingInfoPropertyElapsedPlaybackTime: position,
            MPNowPlayingInfoPropertyPlaybackRate: playing ? 1.0 : 0.0,
        ]
        if let artist = entry.artist { info[MPMediaItemPropertyArtist] = artist }
        if let album = entry.album { info[MPMediaItemPropertyAlbumTitle] = album }
        if let duration { info[MPMediaItemPropertyPlaybackDuration] = duration }
        MPNowPlayingInfoCenter.default().nowPlayingInfo = info
    }

    func deactivate() {
        for (command, target) in targets {
            command.removeTarget(target)
        }
        targets.removeAll()
        MPNowPlayingInfoCenter.default().nowPlayingInfo = nil
    }
}
