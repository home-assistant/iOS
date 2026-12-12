import Foundation
import HAAuthKit

// `TokenInfo` is how the app stores a server's tokens (it is part of `ServerInfo`, in HANetworking),
// and `HATokenInfo` is how HAAuthKit hands them over. The two packages know nothing of each other,
// so the values are converted here, where the app puts them together.

extension TokenInfo {
    init(_ tokenInfo: HATokenInfo) {
        self.init(
            accessToken: tokenInfo.accessToken,
            refreshToken: tokenInfo.refreshToken,
            expiration: tokenInfo.expiration
        )
    }
}

extension HATokenInfo {
    init(_ tokenInfo: TokenInfo) {
        self.init(
            accessToken: tokenInfo.accessToken,
            refreshToken: tokenInfo.refreshToken,
            expiration: tokenInfo.expiration
        )
    }
}
