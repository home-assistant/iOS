import Shared
import UIKit

/// Offers the TV to a phone: a QR code on the screen, renewed now and then, and a sign-in when a
/// phone answers it.
@MainActor
final class TVPairingModel: ObservableObject {
    enum State: Equatable {
        /// Getting a code ready.
        case preparing
        /// Waiting for a phone to scan the code, which is a link into the app.
        case waiting(link: String)
        /// A phone answered, and the TV is signing in with what it sent.
        case signingIn(serverName: String)
        /// The TV is on no network a phone could reach it on.
        case noNetwork
    }

    @Published private(set) var state: State = .preparing
    /// Why the last sign-in did not work.
    @Published private(set) var failure: String?

    /// How long a code stands. The authorization code in the answer lives ten minutes; one made for a
    /// QR code that was photographed an hour ago is of no use to anyone.
    private static let codeLifetime: Duration = .seconds(10 * 60)
    private static let retryDelay: Duration = .seconds(5)

    private let deviceName: String
    private let signIn: ServerSignIn

    init(
        deviceName: String? = nil,
        signIn: ServerSignIn = ServerSignIn()
    ) {
        self.deviceName = deviceName ?? UIDevice.current.name
        self.signIn = signIn
    }

    /// Offers codes until the TV is signed in or the task is cancelled, which is when the page goes.
    func run(onSignedIn: @escaping @MainActor (ServerInfo, HATokenInfo) -> Void) async {
        while !Task.isCancelled {
            let receiver = PairingReceiver(deviceName: deviceName) { [weak self] grant in
                await self?.answer(grant, onSignedIn: onSignedIn) ?? .refused
            }
            defer { receiver.stop() }
            do {
                let offer = try await receiver.start()
                guard let link = offer.url?.absoluteString else {
                    throw PairingError.invalidOffer
                }
                state = .waiting(link: link)
                try await Task.sleep(for: Self.codeLifetime)
                // A phone that answered at the last moment is seen through.
                while case .signingIn = state {
                    try await Task.sleep(for: .seconds(1))
                }
            } catch is CancellationError {
                return
            } catch {
                state = .noNetwork
                try? await Task.sleep(for: Self.retryDelay)
            }
        }
    }

    private func answer(
        _ grant: PairingGrant,
        onSignedIn: @escaping @MainActor (ServerInfo, HATokenInfo) -> Void
    ) async -> PairingReply {
        let previous = state
        failure = nil
        state = .signingIn(serverName: grant.serverName)
        switch await signIn.signIn(with: grant) {
        case let .signedIn(info, token):
            // The phone is answered before the page goes, and the connection with it.
            Task {
                try? await Task.sleep(for: .milliseconds(500))
                onSignedIn(info, token)
            }
            return .signedIn
        case let .failed(reply):
            failure = reply == .refused
                ? L10n.TvApp.Pairing.refused
                : L10n.TvApp.Pairing.serverUnreachable(grant.serverName)
            state = previous
            return reply
        }
    }
}
