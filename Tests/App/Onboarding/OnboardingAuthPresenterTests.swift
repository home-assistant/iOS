@testable import HomeAssistant
@testable import Shared
import Testing

/// The presenter's navigation path is published state, so a step pushed from a network callback's
/// thread still lands on the main thread.
@MainActor
struct OnboardingAuthPresenterTests {
    @Test func aPushFromAnotherThreadLandsOnTheMainThread() async {
        let presenter = OnboardingAuthPresenter()

        await withCheckedContinuation { continuation in
            DispatchQueue.global().async {
                presenter.push(.serversList)
                continuation.resume()
            }
        }
        // Not applied on the pushing thread: it waits for the main queue.
        let deadline = Date().addingTimeInterval(30)
        while presenter.path.isEmpty, Date() < deadline {
            try? await Task.sleep(nanoseconds: 10_000_000)
        }

        #expect(presenter.path == [.serversList])
    }
}
