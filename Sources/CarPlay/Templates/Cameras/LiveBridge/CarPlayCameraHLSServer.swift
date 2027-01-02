#if !os(macOS)
import Foundation
import Network
import Shared

/// Serves the segments of one camera as a live HLS stream over HTTP, for the display CarPlay plays
/// video on: with AirPlay video it is that display, not the phone, that may load the stream.
///
/// The address holds a random token, so other devices on the network can't guess it.
final class CarPlayCameraHLSServer {
    enum ServerError: Error {
        case segmentTooLong
    }

    private struct Segment {
        let sequence: Int
        let duration: TimeInterval
        let data: Data
    }

    private static let playlistSegments = 12
    private static let keptSegments = 30
    private static let segmentsBeforeReady = 2
    /// In seconds. It may not change during a stream, and no segment may round to more.
    private static let targetDuration = 1

    /// Called once on the server's queue, when requests are accepted. A player can open the address right
    /// away: the playlist request is answered as soon as there is video.
    var onListening: ((URL) -> Void)?
    var onFailure: ((Error) -> Void)?

    private let queue = DispatchQueue(label: "carplay-camera-hls-server")
    private let token = UUID().uuidString
    private let makeListener: () throws -> NWListener
    private let findAddresses: () -> [String: String]
    private var listener: NWListener?
    private var connections: [ObjectIdentifier: NWConnection] = [:]
    private var initializationSegment: Data?
    private var segments: [Segment] = []
    private var nextSequence = 0
    private var isReady = false
    /// Connections whose next request is for the playlist, from before there was any video.
    private var waitingConnections: [(connection: NWConnection, buffer: Data)] = []

    init(
        makeListener: @escaping () throws -> NWListener = localNetworkListener,
        findAddresses: @escaping () -> [String: String] = interfaceAddresses
    ) {
        self.makeListener = makeListener
        self.findAddresses = findAddresses
    }

    func start() {
        do {
            let listener = try makeListener()
            listener.newConnectionHandler = { [weak self] in self?.accept($0) }
            listener.stateUpdateHandler = { [weak self] in self?.listenerDidChange(to: $0) }
            self.listener = listener
            listener.start(queue: queue)
        } catch {
            onFailure?(error)
        }
    }

    func stop() {
        queue.async { [self] in
            onListening = nil
            onFailure = nil
            waitingConnections.removeAll()
            listener?.cancel()
            listener = nil
            connections.values.forEach { $0.cancel() }
            connections.removeAll()
            segments.removeAll()
        }
    }

    func setInitializationSegment(_ data: Data) {
        queue.async { [self] in
            initializationSegment = data
        }
    }

    func add(segment data: Data, duration: TimeInterval) {
        queue.async { [self] in
            guard Int(duration.rounded()) <= Self.targetDuration else {
                onFailure?(ServerError.segmentTooLong)
                return
            }
            segments.append(Segment(sequence: nextSequence, duration: duration, data: data))
            nextSequence += 1
            segments.removeFirst(max(0, segments.count - Self.keptSegments))
            announceIfReady()
        }
    }

    private func listenerDidChange(to state: NWListener.State) {
        if case let .failed(error) = state {
            onFailure?(error)
        }
        guard case .ready = state, let port = listener?.port else { return }
        let addresses = findAddresses()
        guard let address = addresses["en0"] ?? addresses.values.sorted().first,
              let url = URL(string: "http://\(address):\(port)/\(token)/live.m3u8") else {
            onFailure?(URLError(.cannotFindHost))
            return
        }
        onListening?(url)
    }

    private func announceIfReady() {
        guard !isReady, segments.count >= Self.segmentsBeforeReady, initializationSegment != nil else { return }
        isReady = true
        let connections = waitingConnections
        waitingConnections = []
        connections.forEach { serve($0.connection, buffer: $0.buffer) }
    }

    // MARK: - Requests

    private func accept(_ connection: NWConnection) {
        let id = ObjectIdentifier(connection)
        connections[id] = connection
        connection.stateUpdateHandler = { [weak self] state in
            if case .cancelled = state { self?.connections[id] = nil }
        }
        connection.start(queue: queue)
        serve(connection, buffer: Data())
    }

    /// Answers the requests in the buffer in order, then waits for more: players reuse a connection.
    private func serve(_ connection: NWConnection, buffer: Data) {
        var buffer = buffer
        while let end = buffer.range(of: Data("\r\n\r\n".utf8)) {
            let request = String(decoding: buffer[..<end.lowerBound], as: UTF8.self).components(separatedBy: "\r\n")
            if !isReady, request[0].contains(".m3u8 ") {
                waitingConnections.append((connection, buffer))
                return
            }
            respond(to: request, on: connection)
            buffer = Data(buffer[end.upperBound...])
        }
        connection.receive(minimumIncompleteLength: 1, maximumLength: 16384) { [weak self] data, _, isComplete, error in
            guard let self, error == nil, !isComplete, let data, buffer.count < 65536 else {
                return connection.cancel()
            }
            serve(connection, buffer: buffer + data)
        }
    }

    private func respond(to lines: [String], on connection: NWConnection) {
        let parts = lines[0].split(separator: " ")
        guard parts.count >= 2, ["GET", "HEAD"].contains(parts[0]) else {
            return send(status: "405 Method Not Allowed", on: connection)
        }

        guard let content = content(forPath: String(parts[1])) else {
            return send(status: "404 Not Found", on: connection)
        }
        let range = lines.first { $0.lowercased().hasPrefix("range:") }.flatMap {
            Self.byteRange(header: $0, length: content.data.count)
        }
        let body = range.map { Data(content.data[$0]) } ?? content.data
        var headers = [
            "Content-Type: \(content.type)",
            "Cache-Control: \(content.type == Self.playlistType ? "no-cache" : "max-age=60")",
            "Accept-Ranges: bytes",
        ]
        if let range {
            headers.append("Content-Range: bytes \(range.lowerBound)-\(range.upperBound - 1)/\(content.data.count)")
        }
        send(
            status: range == nil ? "200 OK" : "206 Partial Content",
            headers: headers,
            body: body,
            includesBody: parts[0] == "GET",
            on: connection
        )
    }

    private func send(
        status: String,
        headers: [String] = [],
        body: Data = Data(),
        includesBody: Bool = true,
        on connection: NWConnection
    ) {
        let head = (["HTTP/1.1 \(status)", "Content-Length: \(body.count)"] + headers).joined(separator: "\r\n")
        connection.send(
            content: Data((head + "\r\n\r\n").utf8) + (includesBody ? body : Data()),
            completion: .contentProcessed { if $0 != nil { connection.cancel() } }
        )
    }

    // MARK: - Content

    private static let playlistType = "application/vnd.apple.mpegurl"

    private func content(forPath path: String) -> (data: Data, type: String)? {
        let components = path.split(separator: "/")
        guard components.count == 2, components[0] == token else { return nil }
        switch components[1] {
        case "live.m3u8":
            return (Data(playlist().utf8), Self.playlistType)
        case "init.mp4":
            return initializationSegment.map { ($0, "video/mp4") }
        default:
            return segments.first { components[1] == "\($0.sequence).m4s" }.map { ($0.data, "video/iso.segment") }
        }
    }

    private func playlist() -> String {
        let listed = segments.suffix(Self.playlistSegments)
        var lines = [
            "#EXTM3U",
            "#EXT-X-VERSION:7",
            "#EXT-X-TARGETDURATION:\(Self.targetDuration)",
            "#EXT-X-MEDIA-SEQUENCE:\(listed.first?.sequence ?? 0)",
            "#EXT-X-INDEPENDENT-SEGMENTS",
            "#EXT-X-MAP:URI=\"init.mp4\"",
        ]
        let format = "#EXTINF:%.3f,\n%d.m4s"
        lines += listed.map { String(format: format, locale: nil, $0.duration, $0.sequence) }
        return lines.joined(separator: "\n") + "\n"
    }

    private static func byteRange(header: String, length: Int) -> Range<Int>? {
        guard let value = header.split(separator: "=").last else { return nil }
        let bounds = value.trimmingCharacters(in: .whitespaces)
            .split(separator: "-", omittingEmptySubsequences: false)
        guard bounds.count == 2, let lower = Int(bounds[0]), lower < length else { return nil }
        let upper = min(Int(bounds[1]) ?? length - 1, length - 1)
        guard lower <= upper else { return nil }
        return lower ..< upper + 1
    }

    /// The display is never reached over the mobile network, and nobody else there should reach this.
    private static func localNetworkListener() throws -> NWListener {
        let parameters = NWParameters.tcp
        parameters.prohibitedInterfaceTypes = [.cellular]
        return try NWListener(using: parameters)
    }

    /// The IPv4 addresses on the local networks: Wi-Fi and cable (`en`), and those of the phone's own
    /// (`ap`, `bridge`). Leaves out the mobile network and VPNs, which the listener isn't reached on.
    static func interfaceAddresses() -> [String: String] {
        var list: UnsafeMutablePointer<ifaddrs>?
        guard getifaddrs(&list) == 0, let first = list else { return [:] }
        defer { freeifaddrs(list) }
        return sequence(first: first, next: { $0.pointee.ifa_next }).reduce(into: [:]) { result, pointer in
            let interface = pointer.pointee
            let name = String(cString: interface.ifa_name)
            guard let address = interface.ifa_addr, address.pointee.sa_family == UInt8(AF_INET),
                  interface.ifa_flags & UInt32(IFF_UP) != 0,
                  ["en", "ap", "bridge"].contains(where: name.hasPrefix) else { return }
            var host = [CChar](repeating: 0, count: Int(NI_MAXHOST))
            let length = socklen_t(address.pointee.sa_len)
            getnameinfo(address, length, &host, socklen_t(host.count), nil, 0, NI_NUMERICHOST)
            result[name] = String(cString: host)
        }
    }
}
#endif
