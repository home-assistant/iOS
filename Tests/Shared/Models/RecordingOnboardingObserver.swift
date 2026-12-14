import Foundation
@testable import Shared

/// Records every onboarding state it is told about, in order.
final class RecordingOnboardingObserver: OnboardingStateObserver {
    private(set) var states: [OnboardingState] = []

    func onboardingStateDidChange(to state: OnboardingState) {
        states.append(state)
    }
}
