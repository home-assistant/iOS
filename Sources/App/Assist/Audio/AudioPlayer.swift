import AVFoundation
import Foundation
import Shared

protocol AudioPlayerProtocol {
    var delegate: AudioPlayerDelegate? { get set }
    func play(url: URL, server: Server?)
    func pause()
}

protocol AudioPlayerDelegate: AnyObject {
    func audioPlayerDidFinishPlaying(_ player: AudioPlayer)
    func volumeIsZero()
}

final class AudioPlayer: NSObject, AudioPlayerProtocol {
    weak var delegate: AudioPlayerDelegate?
    private let player = AVPlayer()
    private var dataPlayer: AVAudioPlayer?
    private var downloadTask: URLSessionDataTask?
    private var itemStatusObservation: NSKeyValueObservation?
    private let outputVolume: () -> Float

    /// `outputVolume` reads the system output volume; tests pass a fixed one.
    init(outputVolume: @escaping () -> Float = { AVAudioSession.sharedInstance().outputVolume }) {
        self.outputVolume = outputVolume
        super.init()
    }

    func play(url: URL, server: Server?) {
        stopCurrentPlayback()

        let audioSession = AVAudioSession.sharedInstance()

        // Each step is attempted independently: if deactivation fails (e.g. while the
        // recorder's capture session is still tearing down), the category switch below must
        // still run — otherwise the session can stay in the output-less .record category
        // and playback is silent.
        do {
            try audioSession.setActive(false)
        } catch {
            Current.Log.error("Failed to deactivate audio session before playback: \(error.localizedDescription)")
        }
        do {
            // Naming the mode matters as much as the category here: it survives a category change on
            // its own, so a preceding on-device transcription would otherwise leave `.measurement`
            // in place and play the response back quietly.
            try audioSession.setCategory(.playback, mode: .default)
        } catch {
            Current.Log.error("Failed to set playback category for audio player: \(error.localizedDescription)")
        }
        do {
            try audioSession.setActive(true)
        } catch {
            Current.Log.error("Failed to activate audio session for audio player: \(error.localizedDescription)")
        }

        let volume = outputVolume()
        Current.Log.verbose("Audio player current volume: \(volume)")

        if volume == 0 {
            delegate?.volumeIsZero()
            return
        }

        // Falls back to streaming when the server is unknown: for the servers streaming can
        // handle, playback keeps working, and the certificate-requiring ones failed either way.
        if let server, requiresCertificateAwareLoading(server: server) {
            downloadAndPlay(url: url, server: server)
        } else {
            playStreaming(url: url)
        }
    }

    /// Stops playback for good: an interrupted response is not resumed, and must not report later
    /// that it finished or failed.
    func pause() {
        stopCurrentPlayback()
    }

    /// Whether audio is playing now.
    var isPlaying: Bool {
        player.timeControlStatus == .playing || dataPlayer?.isPlaying == true
    }

    /// Stops whichever path is currently active so a new `play` never overlaps the previous
    /// audio or receives its finish callbacks. `AVAudioPlayer.stop()` does not fire the
    /// finished-playing delegate, so no spurious `audioPlayerDidFinishPlaying` results.
    private func stopCurrentPlayback() {
        downloadTask?.cancel()
        downloadTask = nil
        dataPlayer?.stop()
        dataPlayer = nil
        NotificationCenter.default.removeObserver(self, name: .AVPlayerItemDidPlayToEndTime, object: nil)
        NotificationCenter.default.removeObserver(self, name: .AVPlayerItemFailedToPlayToEndTime, object: nil)
        itemStatusObservation = nil
        player.replaceCurrentItem(with: nil)
    }

    /// AVPlayer loads media over its own connection, which can neither present the server's
    /// client certificate (mTLS) nor apply the app's TLS security exceptions — so for servers
    /// configured with either, streaming would always fail the handshake.
    private func requiresCertificateAwareLoading(server: Server) -> Bool {
        server.info.connection.clientCertificate != nil ||
            server.info.connection.securityExceptions.hasExceptions
    }

    private func playStreaming(url: URL) {
        let playerItem = AVPlayerItem(url: url)
        player.replaceCurrentItem(with: playerItem)
        player.play()

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(audioDidFinishPlaying(_:)),
            name: .AVPlayerItemDidPlayToEndTime,
            object: playerItem
        )
        // Streamed response audio is requested while the server is still producing it, so the
        // connection can drop mid-way; a failed item must still end playback.
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(audioDidFailToPlay(_:)),
            name: .AVPlayerItemFailedToPlayToEndTime,
            object: playerItem
        )
        // `.initial`: the item may already have failed by the time it is observed.
        itemStatusObservation = playerItem.observe(\.status, options: [.initial, .new]) { [weak self] item, _ in
            guard item.status == .failed else { return }
            DispatchQueue.main.async { [weak self] in
                self?.streamingFailed(item: item)
            }
        }
    }

    private func streamingFailed(item: AVPlayerItem) {
        // Both the status and the notification report a failure; only the first one counts.
        guard player.currentItem === item else { return }
        Current.Log.error("Failed to stream TTS audio: \(item.error?.localizedDescription ?? "unknown error")")
        stopCurrentPlayback()
        finishWithoutPlayback()
    }

    @objc private func audioDidFailToPlay(_ notification: Notification) {
        guard let item = notification.object as? AVPlayerItem else { return }
        DispatchQueue.main.async { [weak self] in
            self?.streamingFailed(item: item)
        }
    }

    private func downloadAndPlay(url: URL, server: Server) {
        downloadTask?.cancel()

        let session = HomeAssistantAPI.makeCertificateAwareURLSession(server: server)
        var task: URLSessionDataTask?
        task = session.dataTask(with: url) { [weak self] data, response, error in
            DispatchQueue.main.async { [weak self] in
                guard let self else { return }
                guard downloadTask === task else { return }
                downloadTask = nil
                handleDownloadResult(data: data, response: response, error: error)
            }
        }
        downloadTask = task
        task?.resume()
        // The running task completes normally; afterwards the session releases its delegate,
        // which URLSession otherwise retains forever.
        session.finishTasksAndInvalidate()
    }

    private func handleDownloadResult(data: Data?, response: URLResponse?, error: Error?) {
        if let error {
            guard (error as? URLError)?.code != .cancelled else { return }
            Current.Log.error("Failed to download TTS audio: \(error.localizedDescription)")
            finishWithoutPlayback()
            return
        }

        if let httpResponse = response as? HTTPURLResponse, !(200 ..< 300).contains(httpResponse.statusCode) {
            Current.Log.error("TTS audio download failed with status code: \(httpResponse.statusCode)")
            finishWithoutPlayback()
            return
        }

        guard let data, !data.isEmpty else {
            Current.Log.error("TTS audio download returned empty data")
            finishWithoutPlayback()
            return
        }

        do {
            dataPlayer = try AVAudioPlayer(data: data)
            dataPlayer?.delegate = self
            dataPlayer?.prepareToPlay()
            if dataPlayer?.play() != true {
                Current.Log.error("AVAudioPlayer failed to start TTS playback")
                finishWithoutPlayback()
            }
        } catch {
            Current.Log.error("Failed to create AVAudioPlayer for TTS: \(error.localizedDescription)")
            finishWithoutPlayback()
        }
    }

    /// Failed playback reports as finished so a continue-conversation pipeline run resumes
    /// listening instead of hanging on audio that will never end.
    private func finishWithoutPlayback() {
        delegate?.audioPlayerDidFinishPlaying(self)
    }

    @objc private func audioDidFinishPlaying(_ notification: Notification) {
        delegate?.audioPlayerDidFinishPlaying(self)
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }
}

extension AudioPlayer: AVAudioPlayerDelegate {
    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        delegate?.audioPlayerDidFinishPlaying(self)
    }
}
