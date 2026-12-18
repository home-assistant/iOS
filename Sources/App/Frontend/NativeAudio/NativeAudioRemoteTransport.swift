import Foundation
import HAKit
import Shared

@MainActor
protocol NativeAudioRemoteTransport: AnyObject {
    var isAuthorized: Bool { get }
    func serverBaseURL() async -> URL?
    func connect(sessionID: String, receive: @escaping ([String: Any]) -> Void) async throws
    func send(type: String, payload: [String: Any]) async throws
    func close()
}

@MainActor
final class NativeAudioServerTransport: NativeAudioRemoteTransport, ServerObserver {
    private final class PendingSend {
        var continuation: CheckedContinuation<Void, Error>?
        var cancellation: HACancellable?
        var deadline: Task<Void, Never>?

        func finish(_ result: Result<Void, Error>) {
            guard let continuation else { return }
            self.continuation = nil
            deadline?.cancel()
            deadline = nil
            cancellation?.cancel()
            cancellation = nil
            continuation.resume(with: result)
        }
    }

    private let server: Server
    private let webhookID: String
    private var receiver: (([String: Any]) -> Void)?
    private var closed = false
    private var subscription: HACancellable?
    private var channelID: String?
    private var pending: CheckedContinuation<Void, Error>?
    private var deadline: Task<Void, Never>?
    private var sends: [UUID: PendingSend] = [:]

    init(server: Server) {
        self.server = server
        self.webhookID = server.info.connection.webhookID
    }

    var isAuthorized: Bool {
        !closed && Current.servers.server(for: server.identifier)?.info.connection.webhookID == webhookID
    }

    func serverBaseURL() async -> URL? {
        guard isAuthorized, let current = Current.servers.server(for: server.identifier) else { return nil }
        return await current.activeURL()
    }

    nonisolated func serversDidChange(_ serverManager: ServerManager) {
        Task { @MainActor [weak self] in
            guard let self, !isAuthorized else { return }
            let receiver = self.receiver
            close()
            receiver?(["type": "channel_error"])
        }
    }

    func connect(sessionID: String, receive: @escaping ([String: Any]) -> Void) async throws {
        guard isAuthorized, let api = Current.api(for: server) else {
            throw NativeAudioPlayer.Failure(code: "server_unavailable")
        }
        receiver = receive
        Current.servers.add(observer: self)
        try await withCheckedThrowingContinuation { continuation in
            pending = continuation
            deadline = Task { [weak self] in
                do { try await Task.sleep(for: .seconds(15)) }
                catch { return }
                self?.finish(.failure(NativeAudioPlayer.Failure(code: "remote_connection_timeout")))
            }
            subscription = api.connection.subscribe(
                to: HARequest(type: .webSocket("mobile_app/native_audio_channel"), data: [
                    "webhook_id": webhookID,
                    "version": 2, "session_id": sessionID,
                ], retryDuration: nil),
                initiated: { [weak self] result in
                    MainActor.assumeIsolated {
                        if case let .failure(error) = result {
                            self?.finish(.failure(error))
                            receive(["type": "channel_error"])
                        }
                    }
                },
                handler: { [weak self] _, data in
                    MainActor.assumeIsolated {
                        guard let self, case let .dictionary(value) = data else { return }
                        if value["type"] as? String == "ready" {
                            guard let id = value["channel_id"] as? String, !id.isEmpty else {
                                self.finish(.failure(NativeAudioPlayer.Failure(code: "invalid_channel")))
                                return
                            }
                            self.channelID = id
                            self.finish(.success(()))
                        }
                        receive(value)
                    }
                }
            )
            api.connectWebSocketIfNeeded()
        }
    }

    func send(type: String, payload: [String: Any]) async throws {
        guard isAuthorized, let channelID, let api = Current.api(for: server) else {
            throw NativeAudioPlayer.Failure(code: "server_unavailable")
        }
        var data = payload
        data["webhook_id"] = webhookID
        data["channel_id"] = channelID
        let id = UUID()
        let pending = PendingSend()
        sends[id] = pending
        defer { sends.removeValue(forKey: id) }
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            pending.continuation = continuation
            pending.deadline = Task { [weak pending] in
                do { try await Task.sleep(for: .seconds(5)) }
                catch { return }
                pending?.finish(.failure(NativeAudioPlayer.Failure(code: "remote_response_timeout")))
            }
            pending.cancellation = api.connection.send(HARequest(
                type: .webSocket(type), data: data, shouldRetry: false,
                retryDuration: .init(value: 5, unit: .seconds)
            )) { result in
                MainActor.assumeIsolated {
                    pending.finish(result.map { _ in () }.mapError { $0 as Error })
                }
            }
        }
    }

    func close() {
        closed = true
        Current.servers.remove(observer: self)
        receiver = nil
        subscription?.cancel()
        subscription = nil
        channelID = nil
        for pending in sends.values {
            pending.finish(.failure(NativeAudioPlayer.Failure(code: "superseded")))
        }
        sends.removeAll()
        finish(.failure(NativeAudioPlayer.Failure(code: "superseded")))
    }

    private func finish(_ result: Result<Void, Error>) {
        deadline?.cancel()
        deadline = nil
        pending?.resume(with: result)
        pending = nil
    }
}
