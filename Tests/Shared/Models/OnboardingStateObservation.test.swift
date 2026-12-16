@testable import Shared
import Testing

struct OnboardingStateObservationTests {
    @Test func onlyAnErrorShowsAnError() {
        #expect(OnboardingState.NeededType.error.shouldShowError)
        #expect(!OnboardingState.NeededType.logout.shouldShowError)
        #expect(!OnboardingState.NeededType.unauthenticated("server", 401).shouldShowError)
    }

    @Test func registeredObserversHearEveryStateUntilUnregistered() {
        let observation = OnboardingStateObservation()
        let observer = RecordingOnboardingObserver()
        observation.register(observer: observer)

        observation.complete()
        observation.needed(.logout)
        observation.unregister(observer: observer)
        observation.complete()

        #expect(observer.states == [.complete, .needed(.logout)])
    }
}
