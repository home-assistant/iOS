import Foundation
import HADevicePairing
import Shared

/// Why an Apple TV was not signed in, in words for the person holding the phone.
enum AppleTVSignInError: LocalizedError, Equatable {
    /// The code is not one an Apple TV shows.
    case invalidCode
    /// The Apple TV runs a version of the app this one cannot talk to.
    case updateRequired
    /// There is no Home Assistant at the address that was entered.
    case notFound(address: String)
    /// Every address of the server asks for a client certificate, which the Apple TV was not given.
    case clientCertificateRequired(serverName: String)
    /// The app has the client certificate, but not in a form it can copy: it was imported before that was kept.
    case clientCertificateMissing(serverName: String)
    /// The Apple TV could not read the client certificate, or not keep it.
    case clientCertificateUnusable
    /// The Apple TV did not answer.
    case unreachable
    /// The Apple TV could not reach the server.
    case serverUnreachable(serverName: String)
    /// The server did not take the sign-in.
    case refused

    var errorDescription: String? {
        typealias Strings = L10n.Settings.AppleTv.Error
        switch self {
        case .invalidCode: return Strings.invalidCode
        case .updateRequired: return Strings.updateRequired
        case let .notFound(address): return Strings.notFound(address)
        case let .clientCertificateRequired(serverName): return Strings.certificateRequired(serverName)
        case let .clientCertificateMissing(serverName): return Strings.certificateMissing(serverName)
        case .clientCertificateUnusable: return Strings.certificateUnusable
        case .unreachable: return Strings.unreachable
        case let .serverUnreachable(serverName): return Strings.serverUnreachable(serverName)
        case .refused: return Strings.refused
        }
    }

    init(_ error: PairingError) {
        switch error {
        case .invalidOffer: self = .invalidCode
        case .unsupportedVersion: self = .updateRequired
        case .noLocalNetwork, .unreachable, .invalidMessage: self = .unreachable
        }
    }

    /// What the Apple TV's answer means, `nil` when it signed in.
    init?(_ reply: PairingReply, serverName: String) {
        switch reply {
        case .signedIn: return nil
        case .serverUnreachable: self = .serverUnreachable(serverName: serverName)
        case .refused: self = .refused
        case .certificateUnusable: self = .clientCertificateUnusable
        case .unknown: self = .updateRequired
        }
    }
}
