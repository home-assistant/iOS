@testable import HomeAssistant
@testable import Shared
import Testing

/// The login page as a step of the onboarding navigation path: the same page only equals and
/// hashes like itself.
@MainActor
struct OnboardingDestinationTests {
    @Test func aLoginPageIsOnlyEqualToItself() throws {
        let details = try OnboardingAuthDetails(baseURL: #require(URL(string: "http://127.0.0.1:9")))
        let first = OnboardingAuthLoginViewModel(authDetails: details)
        let second = OnboardingAuthLoginViewModel(authDetails: details)

        #expect(OnboardingDestination.login(first) == .login(first))
        #expect(OnboardingDestination.login(first) != .login(second))
        #expect(OnboardingDestination.login(first) != .serversList)
        #expect(Set([OnboardingDestination.login(first), .login(first), .login(second)]).count == 2)
    }
}
