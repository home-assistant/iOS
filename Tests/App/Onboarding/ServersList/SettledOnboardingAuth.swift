@testable import HomeAssistant
import PromiseKit
@testable import Shared

/// An authentication flow that settles with a preset outcome instead of contacting the instance.
final class SettledOnboardingAuth: OnboardingAuth {
    private let outcome: Promise<Server>
    private(set) var authenticatedInstances: [DiscoveredHomeAssistant] = []

    init(outcome: Promise<Server>) {
        self.outcome = outcome
        super.init()
    }

    override func authenticate(
        to startInstance: DiscoveredHomeAssistant,
        presenter: OnboardingAuthPresenter
    ) -> Promise<Server> {
        authenticatedInstances.append(startInstance)
        return outcome
    }
}
