import Foundation
@testable import Shared
import Testing

/// The user-facing text Shared adds to HANetworking's types.
struct HANetworkingLocalizationTests {
    @Test func securityLevelsAreDescribed() {
        #expect(
            ConnectionSecurityLevel.lessSecure.description
                == L10n.Settings.ConnectionSection.ConnectionAccessSecurityLevel.LessSecure.title
        )
        #expect(
            ConnectionSecurityLevel.mostSecure.description
                == L10n.Settings.ConnectionSection.ConnectionAccessSecurityLevel.MostSecure.title
        )
    }

    @Test func tokenErrorsAreDescribed() {
        #expect(TokenManager.TokenError.tokenUnavailable.errorDescription == L10n.TokenError.tokenUnavailable)
        #expect(TokenManager.TokenError.expired.errorDescription == L10n.TokenError.expired)
        #expect(TokenManager.TokenError.connectionFailed.errorDescription == L10n.TokenError.connectionFailed)
        #expect(
            TokenManager.TokenError.reauthenticationRequired.errorDescription
                == L10n.TokenError.reauthenticationRequired
        )
    }

    @Test func onlyAMissingURLIsANoActiveURLError() {
        #expect(ServerConnectionError.noActiveURL("Home").isNoActiveURLError)
        #expect(URLError(.timedOut).isNoActiveURLError == false)
        #expect(
            ServerConnectionError.noActiveURL("Home").localizedDescription
                == L10n.Network.Error.NoActiveUrl.description("Home")
        )
    }
}
