import Foundation
import HADevicePairing
import Shared
import WatchKit

/// Offers the watch to its iPhone: a QR code on the screen, and a sign-in for each server the iPhone hands
/// over in answer to it.
@MainActor
final class WatchSignInModel: ObservableObject {
    enum State: Equatable {
        /// Waiting for the iPhone to scan the code. `nil` for the moment it takes to make one.
        case code(QRMatrix?)
        case signingIn(serverName: String)
        /// Signed in to a server, maybe with others left.
        case servers
        case failed(message: String)
    }

    static let shared = WatchSignInModel()

    /// A code that was photographed is of no use for longer than this, and twice this at most.
    private static let codeLifetime: TimeInterval = 10 * 60
    /// How long a server the iPhone knows and the watch does not yet is waited for.
    private static let serverTimeout: TimeInterval = 10

    @Published private(set) var state: State = .code(nil)

    private struct Code {
        let receiver = WatchPairingReceiver()
        let date = Current.date()
    }

    /// The codes that still count, the newest last. The ones before it are kept for an iPhone that scanned one
    /// and is at the login page, also when the screen was closed and opened again since.
    private var codes: [Code] = []
    private let answers = WatchPairingAnswers()
    private var renewal: Task<Void, Never>?
    /// Counts the times the screen was opened, so that a sign-in that ends after it was closed changes nothing
    /// on the next one.
    private var generation = 0
    private let serverSignIn: WatchServerSignIn

    init(serverSignIn: WatchServerSignIn = WatchServerSignIn()) {
        self.serverSignIn = serverSignIn
    }

    /// Shows a code, and takes sign-ins until ``stop()``.
    func start() {
        guard renewal == nil else { return }
        generation += 1
        state = .code(nil)
        // Keeps the screen on, and the app reachable, while the person is busy with the iPhone.
        WatchExtendedRuntimeSessionManager.shared.begin(.signIn)
        // New servers and client certificates, to have them when the sign-in comes.
        WatchServerSync.request()
        renewal = Task { [weak self] in
            while !Task.isCancelled {
                self?.renewCode()
                try? await Task.sleep(for: .seconds(Self.codeLifetime))
            }
        }
    }

    func stop() {
        guard let renewal else { return }
        renewal.cancel()
        self.renewal = nil
        state = .code(nil)
        WatchExtendedRuntimeSessionManager.shared.end(.signIn)
    }

    func showCode() {
        state = .code((codes.last?.receiver).flatMap(Self.matrix(of:)))
    }

    private func renewCode() {
        codes.removeAll { Current.date().timeIntervalSince($0.date) >= 2 * Self.codeLifetime }
        codes.append(Code())
        if case .code = state {
            showCode()
        }
    }

    private static func matrix(of receiver: WatchPairingReceiver) -> QRMatrix? {
        receiver.offer.url.flatMap { QRMatrix($0.absoluteString) }
    }

    // MARK: - What the iPhone sends

    // periphery:ignore - `ExtensionDelegate` calls it when a message arrives, which the scan does not see
    func receive(_ message: HAWatchConnectivity.InteractiveImmediateMessage) {
        Task {
            let answer = await answer(to: WatchSignInPayload(content: message.content))
            message.reply(.init(
                identifier: InteractiveImmediateResponses.watchSignInResponse.rawValue,
                content: answer.content
            ))
        }
    }

    func answer(to payload: WatchSignInPayload?) async -> WatchSignInPayload {
        guard case let .sealed(message) = payload else {
            return .failure(.unknown)
        }
        for code in codes.reversed() {
            do {
                return try await .sealed(code.receiver.answer(message) { [weak self] grant in
                    try await self?.reply(to: grant) ?? .serverUnreachable
                })
            } catch is WatchPairingAnswers.NotWaiting {
                return .failure(.notWaiting)
            } catch PairingError.unsupportedVersion {
                return .failure(.unsupportedVersion)
            } catch {
                // Not made for this code. It may be for another.
            }
        }
        return .failure(renewal == nil ? .notWaiting : .otherCode)
    }

    private func reply(to grant: WatchPairingGrant) async throws -> PairingReply {
        let reply = try await answers.reply(to: grant, isWaiting: renewal != nil) { [weak self] grant in
            await self?.signIn(with: grant) ?? .serverUnreachable
        }
        // The screen was opened again while it signed in, and still asks for what is done.
        if reply == .signedIn, renewal != nil, case .code = state {
            state = .servers
        }
        return reply
    }

    private func signIn(with grant: WatchPairingGrant) async -> PairingReply {
        let generation = generation
        state = .signingIn(serverName: grant.serverName)
        guard let server = await server(withID: grant.serverID) else {
            return fail(.serverUnreachable, serverName: grant.serverName, generation: generation)
        }
        switch await serverSignIn.signIn(to: server, authorizationCode: grant.authorizationCode) {
        case .signedIn:
            if isShown(generation) {
                state = .servers
                WKInterfaceDevice.current().play(.success)
            }
            WatchWidgetComplicationSnapshotStore.update()
            return .signedIn
        case .refused:
            return fail(.refused, serverName: grant.serverName, generation: generation)
        case .unreachable:
            return fail(.serverUnreachable, serverName: grant.serverName, generation: generation)
        }
    }

    /// Whether the screen is still the one the sign-in began on.
    private func isShown(_ generation: Int) -> Bool {
        renewal != nil && generation == self.generation
    }

    private func fail(_ reply: PairingReply, serverName: String, generation: Int) -> PairingReply {
        guard isShown(generation) else { return reply }
        state = .failed(
            message: reply == .refused
                ? L10n.Watch.SignIn.Failed.refused
                : L10n.Watch.SignIn.Failed.unreachable(serverName)
        )
        WKInterfaceDevice.current().play(.failure)
        return reply
    }

    /// The server, which may only just have been added to the iPhone.
    private func server(withID id: String) async -> Server? {
        let deadline = Date().addingTimeInterval(Self.serverTimeout)
        while true {
            if let server = Current.servers.server(for: Identifier<Server>(rawValue: id)) {
                return server
            }
            guard Date() < deadline else { return nil }
            WatchServerSync.request()
            try? await Task.sleep(for: .seconds(2))
        }
    }
}
