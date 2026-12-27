import Foundation

/// Payload of a `watchSignIn` message and of its reply. Key names cross the wire, so never rename them.
public enum WatchSignInPayload: Equatable {
    /// What `HADevicePairing` made: the sign-in on the way there, how it went on the way back.
    case sealed(Data)
    /// Why the watch could not read the sign-in.
    case failure(Failure)

    public enum Failure: String, Codable {
        /// The watch shows no code.
        case notWaiting = "not_waiting"
        /// The sign-in was made for another code, that of another watch for one.
        case otherCode = "other_code"
        /// The two apps' versions do not match.
        case unsupportedVersion = "unsupported_version"
        case unknown

        public init(from decoder: Decoder) throws {
            self = try Self(rawValue: decoder.singleValueContainer().decode(String.self)) ?? .unknown
        }
    }

    public init?(content: [String: Any]) {
        if let data = content["sealed"] as? Data {
            self = .sealed(data)
        } else if let failure = content["failure"] as? String {
            self = .failure(Failure(rawValue: failure) ?? .unknown)
        } else {
            return nil
        }
    }

    public var content: [String: Any] {
        switch self {
        case let .sealed(data): return ["sealed": data]
        case let .failure(failure): return ["failure": failure.rawValue]
        }
    }
}
