import Foundation
import HADevicePairing

extension WatchPairingOffer: @retroactive Identifiable {
    public var id: Data { sessionID }

    /// Reads what a QR code says.
    ///
    /// - Throws: ``AppleWatchSignInError``.
    init(link: String) throws {
        guard let url = URL(string: link) else {
            throw AppleWatchSignInError.invalidCode
        }
        do {
            try self.init(url: url)
        } catch let error as PairingError {
            throw AppleWatchSignInError(error)
        }
    }
}
