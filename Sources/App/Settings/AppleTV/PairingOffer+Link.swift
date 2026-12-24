import Foundation
import HADevicePairing
import Shared

extension PairingOffer: @retroactive Identifiable {
    public var id: Data { sessionID }

    /// Reads what a QR code says.
    ///
    /// - Throws: ``AppleTVSignInError``.
    init(link: String) throws {
        guard let url = URL(string: link) else {
            throw AppleTVSignInError.invalidCode
        }
        do {
            try self.init(url: url)
        } catch let error as PairingError {
            throw AppleTVSignInError(error)
        }
    }

    /// What to call the Apple TV.
    var displayName: String {
        deviceName.isEmpty ? L10n.Settings.AppleTv.unnamedDevice : deviceName
    }
}
