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
        private var _errors: [Error] = []

        var url: URL? { lock.withLock { _url } }
        var errors: [Error] { lock.withLock { _errors } }

        init(of server: CarPlayCameraHLSServer) {
            server.onListening = { [weak self] url in self?.lock.withLock { self?._url = url } }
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

        var isAnswered = false
        let early = Task { @MainActor in
            defer { isAnswered = true }
            return try await response(url)
        }
        try await Task.sleep(nanoseconds: 200_000_000)
        #expect(!isAnswered)
        server.setInitializationSegment(Data("init".utf8))
        add(2, to: server)

        let playlist = try await early.value
        #expect(playlist.status == 200)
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

    /// Sends the parts one by one over one connection and returns what comes back, until it holds `ending`.
    private func exchange(_ parts: [String], port: Int, until ending: String) async throws -> String {
        let port = try #require(NWEndpoint.Port(rawValue: UInt16(port)))
        let connection = NWConnection(host: "127.0.0.1", port: port, using: .tcp)
        defer { connection.cancel() }
        connection.start(queue: .main)
        for part in parts {
            connection.send(content: Data(part.utf8), completion: .idempotent)
            try await Task.sleep(nanoseconds: 100_000_000)
        }
        var answer = ""
        func receive() {
            connection.receive(minimumIncompleteLength: 1, maximumLength: 4096) { data, _, _, error in
                answer += String(decoding: data ?? Data(), as: UTF8.self)
                if error == nil { receive() }
            }
        }
        receive()
        _ = await LoadTolerantDeadline.waitUntil { answer.contains(ending) }
        return answer
    }

    /// Nothing guarantees that a request arrives in one piece.
    @Test func aRequestMayArriveInParts() async throws {
        let server = CarPlayCameraHLSServer(findAddresses: { [loopback] in loopback })
        let events = Events(of: server)
        defer { server.stop() }
        let port = try await #require(start(server, events).port)

        let answer = try await exchange(["GET /guess/init.mp4 HT", "TP/1.1\r\n\r\n"], port: port, until: "\r\n\r\n")

        #expect(answer.hasPrefix("HTTP/1.1 404"))
    }

    /// Nor that it arrives alone. The answers keep the order of the requests.
    @Test func requestsMayArriveTogether() async throws {
        let server = CarPlayCameraHLSServer(findAddresses: { [loopback] in loopback })
        let events = Events(of: server)
        defer { server.stop() }
        let url = try await start(server, events)
        let port = try #require(url.port)
        let folder = url.deletingLastPathComponent().path
        let requests = ["live.m3u8", "init.mp4", "1.m4s"].map { "GET \(folder)/\($0) HTTP/1.1\r\n\r\n" }

        async let exchanged = exchange([requests.joined()], port: port, until: "segment 1")
        try await Task.sleep(nanoseconds: 300_000_000)
        server.setInitializationSegment(Data("init".utf8))
        add(2, to: server)

        let answer = try await exchanged
        let playlist = try #require(answer.range(of: "#EXTM3U"))
        let segment = try #require(answer.range(of: "segment 1"))
        #expect(playlist.lowerBound < segment.lowerBound)
        #expect(answer.components(separatedBy: "HTTP/1.1 200 OK").count == 4)
    }

    /// HLS announces how long segments are at most, and may not change it later.
    @Test func aSegmentLongerThanAnnouncedIsReported() async {
        let server = CarPlayCameraHLSServer(findAddresses: { [loopback] in loopback })
        let events = Events(of: server)
        defer { server.stop() }

        server.add(segment: Data(), duration: 3)

        let isReported = await LoadTolerantDeadline.waitUntil { !events.errors.isEmpty }
        #expect(isReported)
        #expect(events.errors.first is CarPlayCameraHLSServer.ServerError)
    }

    @Test func onlyAddressesOnLocalNetworksAreAnnounced() {
        let interfaces = CarPlayCameraHLSServer.interfaceAddresses().keys
        #expect(interfaces.allSatisfy { name in ["en", "ap", "bridge"].contains { name.hasPrefix($0) } })
    }
}
