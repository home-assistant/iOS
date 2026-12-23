import Foundation
@testable import HomeAssistant
import Network
import SharedTesting
import Testing

@MainActor
struct CarPlayCameraHLSServerTests {
    private final class Events {
        private let lock = NSLock()
        private var _url: URL?
        private var _isReady = false
        private var _errors: [Error] = []

        var url: URL? { lock.withLock { _url } }
        var isReady: Bool { lock.withLock { _isReady } }
        var errors: [Error] { lock.withLock { _errors } }

        init(of server: CarPlayCameraHLSServer) {
            server.onListening = { [weak self] url in self?.lock.withLock { self?._url = url } }
            server.onReady = { [weak self] in self?.lock.withLock { self?._isReady = true } }
            server.onFailure = { [weak self] error in self?.lock.withLock { self?._errors.append(error) } }
        }
    }

    private let loopback = ["en0": "127.0.0.1"]

    private func start(_ server: CarPlayCameraHLSServer, _ events: Events) async throws -> URL {
        server.start()
        _ = await LoadTolerantDeadline.waitUntil { events.url != nil }
        return try #require(events.url)
    }

    private func response(
        _ url: URL,
        method: String = "GET",
        range: String? = nil
    ) async throws -> (status: Int, body: Data, headers: HTTPURLResponse) {
        var request = URLRequest(url: url, cachePolicy: .reloadIgnoringLocalCacheData)
        request.httpMethod = method
        range.map { request.setValue($0, forHTTPHeaderField: "Range") }
        let session = URLSession(configuration: .ephemeral)
        defer { session.finishTasksAndInvalidate() }
        let (data, response) = try await session.data(for: request)
        let http = try #require(response as? HTTPURLResponse)
        return (http.statusCode, data, http)
    }

    private func add(_ count: Int, to server: CarPlayCameraHLSServer) {
        for index in 0 ..< count {
            server.add(segment: Data("segment \(index)".utf8), duration: 0.5)
        }
    }

    /// The player opens the address before there is any video, and must not be turned away.
    @Test func thePlaylistIsAnsweredOnceThereIsVideo() async throws {
        let server = CarPlayCameraHLSServer(findAddresses: { [loopback] in loopback })
        let events = Events(of: server)
        defer { server.stop() }
        let url = try await start(server, events)

        async let early = response(url)
        try await Task.sleep(nanoseconds: 200_000_000)
        #expect(!events.isReady)
        server.setInitializationSegment(Data("init".utf8))
        add(2, to: server)

        let playlist = try await early
        #expect(playlist.status == 200)
        #expect(events.isReady)
        let text = String(decoding: playlist.body, as: UTF8.self)
        #expect(text.contains("#EXT-X-TARGETDURATION:1\n"))
        #expect(text.contains("#EXT-X-MEDIA-SEQUENCE:0\n"))
        #expect(text.contains("#EXT-X-MAP:URI=\"init.mp4\""))
        #expect(text.contains("#EXTINF:0.500,\n1.m4s\n"))
    }

    @Test func segmentsAreServedWholeAndInRanges() async throws {
        let server = CarPlayCameraHLSServer(findAddresses: { [loopback] in loopback })
        let events = Events(of: server)
        defer { server.stop() }
        let folder = try await start(server, events).deletingLastPathComponent()
        server.setInitializationSegment(Data("init".utf8))
        add(2, to: server)

        let initialization = try await response(folder.appendingPathComponent("init.mp4"))
        #expect(initialization.body == Data("init".utf8))

        let segment = folder.appendingPathComponent("1.m4s")
        let whole = try await response(segment)
        #expect(whole.body == Data("segment 1".utf8))
        #expect(whole.headers.value(forHTTPHeaderField: "Content-Type") == "video/iso.segment")

        let part = try await response(segment, range: "bytes=2-4")
        #expect(part.status == 206)
        #expect(part.body == Data("gme".utf8))
        #expect(part.headers.value(forHTTPHeaderField: "Content-Range") == "bytes 2-4/9")

        let rest = try await response(segment, range: "bytes=7-")
        #expect(rest.body == Data(" 1".utf8))

        for unusable in ["bytes=50-60", "bytes=4-2", "bytes"] {
            let ignored = try await response(segment, range: unusable)
            #expect(ignored.status == 200, "\(unusable)")
        }

        let head = try await response(segment, method: "HEAD")
        #expect(head.status == 200)
        #expect(head.body.isEmpty)
    }

    @Test func onlyTheStreamIsServedAndOnlyWithItsToken() async throws {
        let server = CarPlayCameraHLSServer(findAddresses: { [loopback] in loopback })
        let events = Events(of: server)
        defer { server.stop() }
        let url = try await start(server, events)
        server.setInitializationSegment(Data("init".utf8))
        add(2, to: server)
        _ = await LoadTolerantDeadline.waitUntil { events.isReady }

        let root = url.deletingLastPathComponent().deletingLastPathComponent()
        let guessed = try await response(root.appendingPathComponent("guess/live.m3u8"))
        #expect(guessed.status == 404)
        let missing = try await response(url.deletingLastPathComponent().appendingPathComponent("7.m4s"))
        #expect(missing.status == 404)
        let post = try await response(url, method: "POST")
        #expect(post.status == 405)
    }

    /// A long watch must not fill the phone's memory.
    @Test func oldSegmentsAreDropped() async throws {
        let server = CarPlayCameraHLSServer(findAddresses: { [loopback] in loopback })
        let events = Events(of: server)
        defer { server.stop() }
        let url = try await start(server, events)
        server.setInitializationSegment(Data("init".utf8))
        add(40, to: server)

        let playlist = try await String(decoding: response(url).body, as: UTF8.self)
        #expect(playlist.contains("#EXT-X-MEDIA-SEQUENCE:28\n"))
        #expect(playlist.contains("39.m4s"))
        let dropped = try await response(url.deletingLastPathComponent().appendingPathComponent("0.m4s"))
        #expect(dropped.status == 404)
    }

    @Test func withoutAnAddressThereIsNothingToOpen() async {
        let server = CarPlayCameraHLSServer(findAddresses: { [:] })
        let events = Events(of: server)
        defer { server.stop() }
        server.start()

        let hasFailed = await LoadTolerantDeadline.waitUntil { !events.errors.isEmpty }
        #expect(hasFailed)
        #expect(events.url == nil)
    }

    @Test func aPortThatIsTakenIsReported() async throws {
        let first = CarPlayCameraHLSServer(findAddresses: { [loopback] in loopback })
        let firstEvents = Events(of: first)
        defer { first.stop() }
        let port = try await UInt16(#require(start(first, firstEvents).port))

        let second = try CarPlayCameraHLSServer(
            makeListener: { [port = #require(NWEndpoint.Port(rawValue: port))] in
                try NWListener(using: .tcp, on: port)
            },
            findAddresses: { [loopback] in loopback }
        )
        let events = Events(of: second)
        defer { second.stop() }
        second.start()

        let hasFailed = await LoadTolerantDeadline.waitUntil { !events.errors.isEmpty }
        #expect(hasFailed)
    }

    @Test func aPhoneThatCannotListenIsReported() {
        let server = CarPlayCameraHLSServer(makeListener: { throw URLError(.cannotConnectToHost) })
        var errors: [Error] = []
        server.onFailure = { errors.append($0) }

        server.start()

        #expect(errors.first is URLError)
    }

    /// Nothing guarantees that a request arrives in one piece.
    @Test func aRequestMayArriveInParts() async throws {
        let server = CarPlayCameraHLSServer(findAddresses: { [loopback] in loopback })
        let events = Events(of: server)
        defer { server.stop() }
        let port = try await UInt16(#require(start(server, events).port))
        let connection = try NWConnection(
            host: "127.0.0.1",
            port: #require(NWEndpoint.Port(rawValue: port)),
            using: .tcp
        )
        defer { connection.cancel() }
        connection.start(queue: .main)

        for part in ["GET /guess/init.mp4 HT", "TP/1.1\r\n\r\n"] {
            connection.send(content: Data(part.utf8), completion: .idempotent)
            try await Task.sleep(nanoseconds: 100_000_000)
        }
        var answer: Data?
        connection.receive(minimumIncompleteLength: 1, maximumLength: 1024) { data, _, _, _ in answer = data }

        let isAnswered = await LoadTolerantDeadline.waitUntil { answer != nil }
        #expect(isAnswered)
        #expect(String(decoding: answer ?? Data(), as: UTF8.self).hasPrefix("HTTP/1.1 404"))
    }

    @Test func loopbackIsNotAnAddressADisplayCanUse() {
        #expect(!CarPlayCameraHLSServer.interfaceAddresses().values.contains("127.0.0.1"))
    }
}
