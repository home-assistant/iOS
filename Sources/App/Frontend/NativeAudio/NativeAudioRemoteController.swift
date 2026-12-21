import Combine
import Foundation
import Shared

@MainActor
final class NativeAudioRemoteController {
    private struct Cached {
        let fingerprint: Data
        let result: [String: Any]
        let expiresAt: Double
    }

    static let shared = NativeAudioRemoteController(player: .shared)
    private let player: NativeAudioPlayer
    private var owner: String?
    private var sessionID: String?
    private var transport: (any NativeAudioRemoteTransport)?
    private var channelID: String?
    private var generation = UUID()
    private var authorizationTask: Task<Void, Error>?
    private var subscriptions: [AnyCancellable] = []
    private var lastPublished: Date = .distantPast
    private var lastSignature: Data?
    private var cached: [String: Cached] = [:]
    private var inbox: [[String: Any]] = []
    private var processing = false
    private var pendingState: [String: Any]?
    private var publishing = false
    private var publishTask: Task<Bool, Never>?

    init(player: NativeAudioPlayer) {
        self.player = player
        subscriptions.append(player.changes.sink { [weak self] change in
            self?.changed(owner: change.owner, state: change.state)
        })
        subscriptions.append(Timer.publish(every: 5, on: .main, in: .common).autoconnect().sink { [weak self] _ in
            guard let self, let owner else { return }
            changed(owner: owner, state: player.snapshot(for: owner))
        })
    }

    func authorize(
        owner: String, sessionID: String, transport: any NativeAudioRemoteTransport
    ) async throws {
        guard player.owner == owner, player.snapshot(for: owner)["session_id"] as? String == sessionID else {
            throw NativeAudioPlayer.Failure(code: "stale_session")
        }
        if self.owner == owner, self.sessionID == sessionID, self.transport != nil {
            let ticket = generation
            if let authorizationTask { try await authorizationTask.value }
            guard generation == ticket,
                  player.snapshot(for: owner)["session_id"] as? String == sessionID else {
                throw NativeAudioPlayer.Failure(code: "superseded")
            }
            return
        }
        revoke()
        self.owner = owner
        self.sessionID = sessionID
        self.transport = transport
        let ticket = generation
        let task = Task { @MainActor in
            try await self.connect(transport, owner: owner, sessionID: sessionID, ticket: ticket)
        }
        authorizationTask = task
        do {
            try await task.value
            guard generation == ticket,
                  player.snapshot(for: owner)["session_id"] as? String == sessionID else {
                throw NativeAudioPlayer.Failure(code: "superseded")
            }
            authorizationTask = nil
        } catch {
            if generation == ticket { revoke() }
            throw error
        }
    }

    private func connect(
        _ transport: any NativeAudioRemoteTransport, owner: String, sessionID: String, ticket: UUID
    ) async throws {
        guard generation == ticket else { throw NativeAudioPlayer.Failure(code: "superseded") }
        try await transport.connect(sessionID: sessionID) { [weak self] value in
            guard self?.generation == ticket else { return }
            self?.receive(value)
        }
        guard generation == ticket,
              player.snapshot(for: owner)["session_id"] as? String == sessionID else {
            throw NativeAudioPlayer.Failure(code: "superseded")
        }
        guard let task = publishTask, await task.value else {
            throw NativeAudioPlayer.Failure(code: "remote_state_failed")
        }
        guard generation == ticket,
              player.snapshot(for: owner)["session_id"] as? String == sessionID else {
            throw NativeAudioPlayer.Failure(code: "superseded")
        }
    }

    func revoke() {
        generation = UUID()
        authorizationTask?.cancel()
        authorizationTask = nil
        transport?.close()
        transport = nil
        owner = nil
        sessionID = nil
        channelID = nil
        cached.removeAll()
        inbox.removeAll()
        pendingState = nil
        processing = false
        publishing = false
        publishTask = nil
        lastSignature = nil
        lastPublished = .distantPast
    }

    private func changed(owner changedOwner: String, state: [String: Any]) {
        guard let owner, transport != nil else { return }
        guard changedOwner == owner, state["session_id"] as? String == sessionID else {
            if !processing { revoke() }
            return
        }
        var summary = state
        summary.removeValue(forKey: "position")
        summary.removeValue(forKey: "sequence")
        do {
            let signature = try JSONSerialization.data(withJSONObject: summary, options: [.sortedKeys])
            guard signature != lastSignature || Date().timeIntervalSince(lastPublished) >= 5 else { return }
            lastSignature = signature
            lastPublished = Date()
            publish(state)
        } catch {
            Current.Log.error("Native audio remote state serialization failed: \(error)")
        }
    }

    private func publish(_ state: [String: Any]) {
        pendingState = state
        guard !processing, !publishing, let transport else { return }
        publishing = true
        let ticket = generation
        publishTask = Task { [weak self] in
            guard let self else { return false }
            defer {
                if ticket == generation { publishing = false }
            }
            while ticket == generation, let state = pendingState {
                pendingState = nil
                do {
                    try await transport.send(type: "mobile_app/native_audio_state", payload: ["state": state])
                } catch {
                    Current.Log.warning("Native audio remote state report failed: \(error)")
                    return false
                }
            }
            return ticket == generation
        }
    }

    private func receive(_ data: [String: Any]) {
        if data["type"] as? String == "channel_error" {
            Current.Log.warning("Native audio remote channel is no longer authorized")
            revoke()
            return
        }
        if data["type"] as? String == "ready" {
            channelID = data["channel_id"] as? String
            if let owner { publish(player.snapshot(for: owner)) }
            return
        }
        guard inbox.count < 16 else {
            Current.Log.error("Native audio remote command queue is full")
            return
        }
        inbox.append(data)
        guard !processing else { return }
        processing = true
        let ticket = generation
        Task { [weak self] in
            guard let self else { return }
            defer {
                if ticket == generation {
                    processing = false
                    if let owner {
                        if player.snapshot(for: owner)["session_id"] as? String != sessionID {
                            revoke()
                        } else {
                            publish(player.snapshot(for: owner))
                        }
                    }
                }
            }
            _ = await publishTask?.value
            while ticket == generation, !inbox.isEmpty {
                await execute(inbox.removeFirst())
            }
        }
    }

    private func execute(_ data: [String: Any]) async {
        guard let owner, let transport, let channelID,
              let commandID = data["command_id"] as? String else {
            Current.Log.warning("Native audio remote command rejected: invalid_request")
            return
        }
        let ticket = generation
        var reply: [String: Any] = ["command_id": commandID]
        do {
            guard transport.isAuthorized else { throw NativeAudioPlayer.Failure(code: "permission_required") }
            cached = cached.filter { $0.value.expiresAt > Date().timeIntervalSince1970 }
            let fingerprint = try JSONSerialization.data(withJSONObject: data, options: [.sortedKeys])
            if let previous = cached[commandID] {
                guard previous.fingerprint == fingerprint else {
                    throw NativeAudioPlayer.Failure(code: "command_id_reused")
                }
                try await transport.send(type: "mobile_app/native_audio_result", payload: previous.result)
                return
            }
            let command = try await remoteCommand(data, transport: transport, channelID: channelID, ticket: ticket)
            guard cached.count < 128 else { throw NativeAudioPlayer.Failure(code: "remote_busy") }
            let current = player.snapshot(for: owner)
            guard command.sessionID == sessionID, current["session_id"] as? String == sessionID else {
                throw NativeAudioPlayer.Failure(code: "stale_session")
            }
            guard current["queue_revision"] as? Int == command.revision else {
                throw NativeAudioQueueError.staleQueue
            }
            _ = try await player.handle(command.request, owner: owner)
            guard ticket == generation else { throw NativeAudioPlayer.Failure(code: "superseded") }
            reply["success"] = true
            reply["state"] = player.snapshot(for: owner)
            cached[commandID] = Cached(fingerprint: fingerprint, result: reply, expiresAt: command.expiresAt)
        } catch {
            let code: String
            switch error {
            case let error as NativeAudioPlayer.Failure: code = error.code
            case let error as NativeAudioQueueError: code = error.rawValue
            case let error as NativeAudioRequest.Failure: code = error.rawValue
            default: code = "invalid_request"
            }
            Current.Log.warning("Native audio remote command rejected: \(code)")
            reply["success"] = false
            reply["error"] = code
            reply["state"] = player.snapshot(for: owner)
        }
        do {
            try await transport.send(type: "mobile_app/native_audio_result", payload: reply)
        } catch {
            Current.Log.error("Native audio remote command result could not be delivered: \(error)")
        }
    }

    private func remoteCommand(
        _ data: [String: Any], transport: any NativeAudioRemoteTransport, channelID: String, ticket: UUID
    ) async throws -> NativeAudioRemoteCommand {
        let payload = data["payload"] as? [String: Any]
        let item = payload?["item"] as? [String: Any]
        let resource = item?["resource"] as? [String: Any]
        var baseURL: URL?
        if data["type"] as? String == "play_media", resource?["server_path"] != nil {
            baseURL = await transport.serverBaseURL()
            guard ticket == generation, transport.isAuthorized else {
                throw NativeAudioPlayer.Failure(code: "superseded")
            }
            guard baseURL != nil else { throw NativeAudioPlayer.Failure(code: "server_unavailable") }
        }
        return try NativeAudioRemoteCommand(data, channelID: channelID, now: Date(), serverBaseURL: baseURL)
    }
}
