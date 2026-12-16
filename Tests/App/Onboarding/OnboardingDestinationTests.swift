import Foundation
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import Testing

/// The login page as a step of the onboarding navigation path: the same page only equals and
/// hashes like itself. Making a login page prepares WebKit's Enhanced Security override in the
/// standard defaults, which other suites read, so the suite holds the shared-state lock and puts the
/// override back.
@MainActor
@Suite(.sharedState)
struct OnboardingDestinationTests {
    @Test func aLoginPageIsOnlyEqualToItself() throws {
        let key = WebKitEnhancedSecurity.heuristicsDefaultsKey
        let previous = UserDefaults.standard.object(forKey: key)
        defer { UserDefaults.standard.set(previous, forKey: key) }

        let details = try OnboardingAuthDetails(baseURL: #require(URL(string: "http://127.0.0.1:9")))
        let first = OnboardingAuthLoginViewModel(authDetails: details)
        let second = OnboardingAuthLoginViewModel(authDetails: details)

        #expect(OnboardingDestination.login(first) == .login(first))
        #expect(OnboardingDestination.login(first) != .login(second))
        #expect(OnboardingDestination.login(first) != .serversList)
        #expect(Set([OnboardingDestination.login(first), .login(first), .login(second)]).count == 2)
    }
}
