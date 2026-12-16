import AVFoundation
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import Testing

/// The Assist response player: muted output is reported instead of played, a server reachable
/// with the app's own TLS settings is streamed, and one that needs them has its audio downloaded
/// first. Every way playback ends, including each way the download can fail, is reported as
/// finished so a continued conversation resumes listening. Audio is served from loopback only.
///
/// `.sharedState`: playback configures the process-wide audio session.
@Suite(.sharedState)
@MainActor
struct AudioPlayerTests {
    /// A short, quiet 8 kHz 8-bit mono WAV whose bytes are all ASCII, so the canned HTTP server
    /// (which serves a string) can send it unchanged.
    private static let wav: String = {
        func le32(_ value: UInt32) -> String {
            String(decoding: withUnsafeBytes(of: value.littleEndian) { Array($0) }, as: UTF8.self)
        }
        func le16(_ value: UInt16) -> String {
            String(decoding: withUnsafeBytes(of: value.littleEndian) { Array($0) }, as: UTF8.self)
        }
        let samples = String(repeating: "\u{7F}", count: 800)
        return "RIFF" + le32(36 + 800) + "WAVE" + "fmt " + le32(16) + le16(1) + le16(1) + le32(8000) +
            le32(8000) + le16(1) + le16(8) + "data" + le32(800) + samples
    }()

    /// A server that streaming can't handle: one with a stored TLS exception.
    private func certificateServer() throws -> Server {
        var info = ServerInfo.loopback()
        let exception = try JSONDecoder().decode(SecurityException.self, from: Data(#""AAAA""#.utf8))
        info.connection.securityExceptions = SecurityExceptions(exceptions: [exception])
        return Server.fake(initial: info)
    }

    /// Plays `url` and waits for the player to report it finished.
    private func playUntilFinished(
        _ player: AudioPlayer,
        _ delegate: AudioPlayerDelegateSpy,
        url: URL,
        server: Server?
    ) async -> Bool {
        player.delegate = delegate
        player.play(url: url, server: server)
        return await LoadTolerantDeadline.waitUntil { delegate.finished > 0 }
    }

    /// Serves `response` once per request on loopback for the duration of `body`.
    private func serving(
        _ response: String,
        _ body: (URL) async throws -> Void
    ) async throws {
        let server = try CannedHTTPResponseServer(response: response)
        defer { server.stop() }
        let port = try await #require(server.waitForPort())
        try await body(#require(URL(string: "http://127.0.0.1:\(port)/api/tts_proxy/response.wav")))
    }

    @Test func mutedOutputIsReportedInsteadOfPlayed() throws {
        let player = AudioPlayer(outputVolume: { 0 })
        let delegate = AudioPlayerDelegateSpy()
        player.delegate = delegate

        try player.play(url: #require(URL(string: "http://127.0.0.1:9/tts.wav")), server: nil)

        #expect(delegate.volumeWasZero == 1)
        #expect(delegate.finished == 0)
    }

    /// By default the system output volume decides: muted output is reported, anything else plays
    /// the audio to its end.
    @Test func theSystemVolumeDecidesByDefault() async throws {
        let file = FileManager.default.temporaryDirectory.appendingPathComponent("\(UUID().uuidString).wav")
        try Data(Self.wav.utf8).write(to: file)
        defer { try? FileManager.default.removeItem(at: file) }
        let player = AudioPlayer()
        let delegate = AudioPlayerDelegateSpy()
        player.delegate = delegate

        player.play(url: file, server: nil)

        await #expect(LoadTolerantDeadline.waitUntil { delegate.volumeWasZero + delegate.finished == 1 })
        #expect((delegate.volumeWasZero == 1) == (AVAudioSession.sharedInstance().outputVolume == 0))
    }

    /// Without a server to look at, the audio is streamed.
    @Test func audioIsStreamedWithoutAServer() async throws {
        let file = FileManager.default.temporaryDirectory.appendingPathComponent("\(UUID().uuidString).wav")
        try Data(Self.wav.utf8).write(to: file)
        defer { try? FileManager.default.removeItem(at: file) }
        let player = AudioPlayer(outputVolume: { 0.5 })
        let delegate = AudioPlayerDelegateSpy()

        await #expect(playUntilFinished(player, delegate, url: file, server: nil))
        #expect(delegate.volumeWasZero == 0)
    }

    /// A server with a TLS exception has its audio downloaded and played from memory.
    @Test func audioFromACertificateServerIsDownloadedAndPlayed() async throws {
        let server = try certificateServer()
        try await serving(CannedHTTPResponseServer.httpResponse(status: "200 OK", body: Self.wav)) { url in
            let player = AudioPlayer(outputVolume: { 0.5 })
            let delegate = AudioPlayerDelegateSpy()

            await #expect(playUntilFinished(player, delegate, url: url, server: server))
            #expect(delegate.finished == 1)
        }
    }

    /// Every failed download still reports playback as finished.
    @Test(arguments: [
        CannedHTTPResponseServer.httpResponse(status: "404 Not Found", body: "missing"),
        CannedHTTPResponseServer.httpResponse(status: "200 OK", body: ""),
        CannedHTTPResponseServer.httpResponse(status: "200 OK", body: "not audio at all"),
    ])
    func aFailedDownloadReportsPlaybackAsFinished(_ response: String) async throws {
        let server = try certificateServer()
        try await serving(response) { url in
            let player = AudioPlayer(outputVolume: { 0.5 })
            let delegate = AudioPlayerDelegateSpy()

            await #expect(playUntilFinished(player, delegate, url: url, server: server))
        }
    }

    @Test func anUnreachableServerReportsPlaybackAsFinished() async throws {
        let player = AudioPlayer(outputVolume: { 0.5 })
        let delegate = AudioPlayerDelegateSpy()

        try await #expect(playUntilFinished(
            player,
            delegate,
            url: #require(URL(string: "http://127.0.0.1:9/tts.wav")),
            server: certificateServer()
        ))
    }

    /// Streamed response audio is fetched while the server still produces it, so a stream that
    /// fails still reports playback as finished, once.
    @Test func aFailedStreamReportsPlaybackAsFinished() async throws {
        let player = AudioPlayer(outputVolume: { 0.5 })
        let delegate = AudioPlayerDelegateSpy()

        try await #expect(playUntilFinished(
            player,
            delegate,
            url: #require(URL(string: "http://127.0.0.1:9/api/tts_proxy/stream.mp3")),
            server: nil
        ))
        for _ in 0 ..< 20 {
            await Task.yield()
            try await Task.sleep(for: .milliseconds(10))
        }
        #expect(delegate.finished == 1)
    }

    /// Streaming garbage fails the item rather than playing it.
    @Test func aStreamThatIsNotAudioReportsPlaybackAsFinished() async throws {
        try await serving(CannedHTTPResponseServer.httpResponse(status: "200 OK", body: "not audio at all")) { url in
            let player = AudioPlayer(outputVolume: { 0.5 })
            let delegate = AudioPlayerDelegateSpy()

            await #expect(playUntilFinished(player, delegate, url: url, server: nil))
        }
    }

    /// Streamed response audio plays while the server is still producing it: playback starts before
    /// the response has arrived in full.
    @Test func streamedAudioPlaysBeforeTheResponseEnds() async throws {
        // Twelve seconds of speech, sent at a third of the rate it plays at: nine seconds to send.
        let audio = try Data(
            contentsOf: URL(fileURLWithPath: #filePath)
                .deletingLastPathComponent()
                .appendingPathComponent("StreamedResponse.mp3")
        )
        let server = try TricklingHTTPResponseServer(
            body: audio,
            contentType: "audio/mpeg",
            pieceSize: 1024,
            interval: 0.25
        )
        defer { server.stop() }
        let port = try await #require(server.waitForPort())
        let player = AudioPlayer(outputVolume: { 0.5 })
        let delegate = AudioPlayerDelegateSpy()
        player.delegate = delegate

        try player.play(url: #require(URL(string: "http://127.0.0.1:\(port)/api/tts_proxy/stream.mp3")), server: nil)

        await #expect(LoadTolerantDeadline.waitUntil { player.isPlaying || server.hasFinishedSending })
        #expect(player.isPlaying)
        #expect(!server.hasFinishedSending)
        #expect(delegate.finished == 0)
        player.pause()
    }

    /// An interrupted response stays silent: it is not resumed, and it does not report later that it
    /// finished or failed, which would reopen the microphone for a response nobody heard.
    @Test func pausingDiscardsTheResponse() async throws {
        let player = AudioPlayer(outputVolume: { 0.5 })
        let delegate = AudioPlayerDelegateSpy()
        player.delegate = delegate

        try player.play(url: #require(URL(string: "http://127.0.0.1:9/api/tts_proxy/stream.mp3")), server: nil)
        player.pause()

        for _ in 0 ..< 50 {
            await Task.yield()
            try await Task.sleep(for: .milliseconds(20))
        }
        #expect(delegate.finished == 0)
        #expect(!player.isPlaying)
    }

    /// Pausing cancels a download in flight, which is not a failure to report: nothing finishes.
    @Test func pausingCancelsTheDownloadSilently() async throws {
        // A server that accepts the connection and never answers keeps the download in flight.
        let listener = try CannedHTTPResponseServer(response: "")
        defer { listener.stop() }
        let port = try await #require(listener.waitForPort())
        let player = AudioPlayer(outputVolume: { 0.5 })
        let delegate = AudioPlayerDelegateSpy()
        player.delegate = delegate

        try player.play(url: #require(URL(string: "http://127.0.0.1:\(port)/tts.wav")), server: certificateServer())
        player.pause()

        // The cancellation lands on the main queue; give it a few turns to (not) report.
        for _ in 0 ..< 20 {
            await Task.yield()
            try await Task.sleep(for: .milliseconds(10))
        }
        #expect(delegate.finished == 0)
    }
}
