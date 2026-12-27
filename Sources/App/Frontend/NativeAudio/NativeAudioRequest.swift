import Foundation

enum NativeAudioRequest {
    enum Failure: String, Error {
        case invalidRequest = "invalid_request"
        case unsupportedVersion = "unsupported_version"
        case unsupportedCommand = "unsupported_command"
    }

    enum Control: String {
        case pause, resume, stop, next, previous
        case unknown
    }

    case capabilities
    case authorize
    case authorizeRemote
    case revokeRemote
    case state
    case queue(sessionID: String)
    case replace(queue: NativeAudioQueue, autoplay: Bool)
    case append(sessionID: String, revision: Int, items: [NativeAudioQueueItem])
    case playMedia(sessionID: String, revision: Int, item: NativeAudioQueueItem)
    case remove(sessionID: String, revision: Int, ids: [String])
    case reorder(sessionID: String, revision: Int, ids: [String])
    case resource(sessionID: String, revision: Int, itemID: String, resource: NativeAudioQueueItem.Resource)
    case select(sessionID: String, itemID: String)
    case control(sessionID: String, action: Control)
    case seek(sessionID: String, position: Double)
    case volume(sessionID: String, volume: Double)

    private struct Envelope: Decodable {
        let version: Int
        let type: String
        let payload: Payload
    }

    private struct Payload: Decodable {
        let sessionID: String?
        let expectedRevision: Int?
        let items: [NativeAudioQueueItem]?
        let item: NativeAudioQueueItem?
        let ids: [String]?
        let itemID: String?
        let startID: String?
        let resource: NativeAudioQueueItem.Resource?
        let autoplay: Bool?
        let position: Double?
        let volume: Double?

        enum CodingKeys: String, CodingKey {
            case sessionID = "session_id"
            case expectedRevision = "expected_revision"
            case items, item, ids
            case itemID = "item_id"
            case startID = "start_id"
            case resource, autoplay, position, volume
        }
    }

    init(data: Data) throws {
        let envelope = try JSONDecoder().decode(Envelope.self, from: data)
        guard envelope.version == 1 else { throw Failure.unsupportedVersion }
        let payload = envelope.payload
        switch envelope.type {
        case "capabilities":
            self = .capabilities
        case "authorize":
            self = .authorize
        case "remote/authorize":
            self = .authorizeRemote
        case "remote/revoke":
            self = .revokeRemote
        case "state":
            self = .state
        case "queue/replace":
            self = try .replace(
                queue: NativeAudioQueue(items: Self.require(payload.items), startID: payload.startID),
                autoplay: payload.autoplay ?? true
            )
        default:
            self = try Self.sessionRequest(type: envelope.type, payload: payload)
        }
    }

    private static func sessionRequest(type: String, payload: Payload) throws -> Self {
        let sessionID = try require(payload.sessionID)
        guard !sessionID.isEmpty else { throw Failure.invalidRequest }
        switch type {
        case "queue/get":
            return .queue(sessionID: sessionID)
        case "play_media":
            let revision = try require(payload.expectedRevision)
            let item = try require(payload.item)
            guard revision >= 1, item.resource != nil else {
                throw Failure.invalidRequest
            }
            try item.validate()
            return .playMedia(sessionID: sessionID, revision: revision, item: item)
        case "queue/append", "queue/remove", "queue/reorder", "queue/resource":
            return try queueMutation(type: type, sessionID: sessionID, payload: payload)
        case "select":
            let itemID = try require(payload.itemID)
            guard !itemID.isEmpty else { throw Failure.invalidRequest }
            return .select(sessionID: sessionID, itemID: itemID)
        case "seek":
            let position = try require(payload.position)
            guard position.isFinite, position >= 0 else { throw Failure.invalidRequest }
            return .seek(sessionID: sessionID, position: position)
        case "volume":
            let volume = try require(payload.volume)
            guard volume.isFinite, (0 ... 1).contains(volume) else { throw Failure.invalidRequest }
            return .volume(sessionID: sessionID, volume: volume)
        default:
            let action = Control(rawValue: type) ?? .unknown
            guard action != .unknown else { throw Failure.unsupportedCommand }
            return .control(sessionID: sessionID, action: action)
        }
    }

    private static func queueMutation(type: String, sessionID: String, payload: Payload) throws -> Self {
        let revision = try require(payload.expectedRevision)
        guard revision >= 1 else { throw Failure.invalidRequest }
        switch type {
        case "queue/append":
            let items = try require(payload.items)
            _ = try NativeAudioQueue(items: items)
            return .append(sessionID: sessionID, revision: revision, items: items)
        case "queue/remove":
            return try .remove(sessionID: sessionID, revision: revision, ids: require(payload.ids))
        case "queue/reorder":
            return try .reorder(sessionID: sessionID, revision: revision, ids: require(payload.ids))
        case "queue/resource":
            let itemID = try require(payload.itemID)
            guard !itemID.isEmpty else { throw Failure.invalidRequest }
            let resource = try require(payload.resource)
            try resource.validate()
            return .resource(sessionID: sessionID, revision: revision, itemID: itemID, resource: resource)
        default:
            throw Failure.unsupportedCommand
        }
    }

    private static func require<Value>(_ value: Value?) throws -> Value {
        guard let value else { throw Failure.invalidRequest }
        return value
    }
}
