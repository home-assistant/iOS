import Shared

/// Records every onboarding state an `OnboardingStateObservation` reports to it.
final class RecordingOnboardingStateObserver: OnboardingStateObserver {
    private(set) var states: [OnboardingState] = []

    func onboardingStateDidChange(to state: OnboardingState) {
        states.append(state)
    }
}
