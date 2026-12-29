import CryptoKit
import Foundation
import Network

/// The TV's side: waits on the local network for a phone to hand it a sign-in.
///
/// One receiver is one offer, and one QR code: it takes the first grant that was encrypted for it
/// and nothing after. Stop it and make another for a fresh code.
public final class PairingReceiver: @unchecked Sendable {
    /// Signs in with what the phone handed over, and says how that went.
    public typealias Handler = @Sendable (PairingGrant) async -> PairingReply

    /// How long a phone that connected has to say something.
    private static let messageTimeout: Duration = .seconds(10)

    private let deviceName: String
    private let hosts: @Sendable () -> [String]
    private let handler: Handler
    private let privateKey = Curve25519.KeyAgreement.PrivateKey()
    private let sessionID = Data((0 ..< PairingOffer.sessionIDLength).map { _ in UInt8.random(in: .min ... .max) })
    private let queue = DispatchQueue(label: "io.home-assistant.pairing.receiver")
    private let lock = NSLock()
    private var listener: NWListener?
    /// Whether a grant is being used, or was: the offer is good for one.
    private var isTaken = false

    /// - Parameters:
    ///   - deviceName: what to call this TV on the phone.
    ///   - handler: signs in with a grant. After an answer other than ``PairingReply/signedIn`` the
    ///     offer stands, and the phone can try again.
    public convenience init(deviceName: String, handler: @escaping Handler) {
        self.init(deviceName: deviceName, hosts: { LocalAddress.all() }, handler: handler)
    }

    init(deviceName: String, hosts: @escaping @Sendable () -> [String], handler: @escaping Handler) {
        self.deviceName = deviceName
        self.hosts = hosts
        self.handler = handler
    }

    /// Starts waiting, and says what to put in the QR code.
    public func start() async throws -> PairingOffer {
        let hosts = hosts()
        guard !hosts.isEmpty else {
            throw PairingError.noLocalNetwork
        }
        let listener = try NWListener(using: .tcp)
        listener.newConnectionHandler = { [weak self] connection in
            guard let self else {
                connection.cancel()
                return
            }
            Task { await self.serve(PairingChannel(connection)) }
        }
        lock.withLock { self.listener = listener }
        let port: UInt16 = try await withCheckedThrowingContinuation { continuation in
            let outcome = SingleOutcome(continuation)
            listener.stateUpdateHandler = { [weak listener] state in
                switch state {
                case .ready:
                    outcome.resume(with: .success(listener?.port?.rawValue ?? 0))
                case .failed, .cancelled:
                    outcome.resume(with: .failure(PairingError.noLocalNetwork))
                default:
                    break
                }
            }
            listener.start(queue: queue)
        }
        return PairingOffer(
            deviceName: deviceName,
            hosts: hosts,
            port: port,
            publicKey: privateKey.publicKey.rawRepresentation,
            sessionID: sessionID,
            takesCertificate: true
        )
    }

    public func stop() {
        lock.withLock {
            listener?.cancel()
            listener = nil
        }
    }

    deinit {
        listener?.cancel()
    }

    private func serve(_ channel: PairingChannel) async {
        defer { channel.close() }
        do {
            try await channel.open(timeout: Self.messageTimeout)
            let envelope = try await JSONDecoder().decode(
                PairingEnvelope.self,
                from: channel.receive(timeout: Self.messageTimeout)
            )
            guard envelope.version == PairingOffer.currentVersion else {
                return
            }
            let cipher = try PairingCipher(
                privateKey: privateKey,
                peerPublicKey: envelope.publicKey,
                sessionID: sessionID
            )
            let grant = try cipher.open(envelope.sealedGrant, as: PairingGrant.self, .toTV)
            // Only what was encrypted for this offer takes it: anything else on the network that
            // connects changes nothing.
            guard take() else {
                return
            }
            let reply = await handler(grant)
            if reply != .signedIn {
                release()
            }
            try await channel.send(cipher.seal(reply, .toPhone))
        } catch {
            // Not a phone with a grant for this offer, or one that went away. The offer stands.
        }
    }

    private func take() -> Bool {
        lock.withLock {
            defer { isTaken = true }
            return !isTaken
        }
    }

    private func release() {
        lock.withLock { isTaken = false }
    }
}
