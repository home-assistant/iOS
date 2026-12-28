import Foundation
import HADevicePairing
import Shared

/// Why an Apple Watch was not signed in, in words for the person holding the phone.
enum AppleWatchSignInError: LocalizedError, Equatable {
    /// The code is not one an Apple Watch shows.
    case invalidCode
    /// The code is not one the paired watch shows now.
    case otherWatch
    /// One of the two apps is too old for the other.
    case updateRequired
    /// The watch did not answer.
    case unreachable
    /// The watch, or the phone, could not reach the server.
    case serverUnreachable(serverName: String)
    /// The server did not take the sign-in.
    case refused

    var errorDescription: String? {
        typealias Strings = L10n.Settings.AppleWatch.SignIn.Error
        switch self {
        case .invalidCode: return Strings.invalidCode
        case .otherWatch: return Strings.otherWatch
        case .updateRequired: return Strings.updateRequired
        case .unreachable: return Strings.unreachable
        case let .serverUnreachable(serverName): return Strings.serverUnreachable(serverName)
        case .refused: return Strings.refused
        }
    }

    init(_ error: PairingError) {
        switch error {
        case .invalidOffer: self = .invalidCode
        case .unsupportedVersion: self = .updateRequired
        case .invalidMessage: self = .otherWatch
        case .noLocalNetwork, .unreachable: self = .unreachable
        }
    }

    init(_ failure: WatchSignInPayload.Failure) {
        switch failure {
        case .notWaiting: self = .unreachable
        case .otherCode: self = .otherWatch
        case .unsupportedVersion, .unknown: self = .updateRequired
        }
    }

    /// What the watch's answer means, `nil` when it signed in.
    init?(_ reply: PairingReply, serverName: String) {
        switch reply {
        case .signedIn: return nil
        case .serverUnreachable: self = .serverUnreachable(serverName: serverName)
        case .refused: self = .refused
        case .certificateUnusable, .unknown: self = .updateRequired
        }
    }
}
