import Alamofire
import Foundation

public struct TokenInfo: Codable, Equatable {
    public var accessToken: String
    public var expiration: Date
    public var refreshToken: String

    public init(accessToken: String, refreshToken: String, expiration: Date) {
        self.accessToken = accessToken
        self.refreshToken = refreshToken
        self.expiration = expiration
    }

    public static func == (lhs: TokenInfo, rhs: TokenInfo) -> Bool {
        lhs.refreshToken == rhs.refreshToken
            && lhs.accessToken == rhs.accessToken
    }
}

extension TokenInfo: AuthenticationCredential {
    public var requiresRefresh: Bool {
        expiration.addingTimeInterval(-60) < HANetworkingEnvironment.current.date()
    }
}
