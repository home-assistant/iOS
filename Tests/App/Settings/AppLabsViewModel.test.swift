@testable import HomeAssistant
import Testing

/// Native Home is only stored as on once its warning is confirmed; everything else is stored straight
/// from the switch.
@MainActor
struct AppLabsViewModelTests {
    private final class StoreSpy {
        var stored: [(AppLabsFeature, Bool)] = []
    }

    private func makeViewModel() -> (AppLabsViewModel, StoreSpy) {
        let spy = StoreSpy()
        let viewModel = AppLabsViewModel(store: { spy.stored.append(($0, $1)) })
        return (viewModel, spy)
    }

    @Test func turningNativeHomeOnShowsTheWarningWithoutStoringIt() {
        let (viewModel, spy) = makeViewModel()

        viewModel.setEnabled(true, for: .nativeHome)

        #expect(viewModel.isShowingNativeHomeWarning)
        #expect(spy.stored.isEmpty)
    }

    @Test func confirmingTheWarningTurnsNativeHomeOn() throws {
        let (viewModel, spy) = makeViewModel()
        viewModel.setEnabled(true, for: .nativeHome)

        viewModel.confirmNativeHome()

        #expect(!viewModel.isShowingNativeHomeWarning)
        #expect(spy.stored.count == 1)
        let stored = try #require(spy.stored.first)
        #expect(stored.0 == .nativeHome)
        #expect(stored.1 == true)
    }

    @Test func cancellingTheWarningLeavesNativeHomeOff() {
        let (viewModel, spy) = makeViewModel()
        viewModel.setEnabled(true, for: .nativeHome)

        viewModel.cancelNativeHome()

        #expect(!viewModel.isShowingNativeHomeWarning)
        #expect(spy.stored.isEmpty)
    }

    /// Swiping the sheet away sets the presentation binding back to false, which stores nothing.
    @Test func dismissingTheWarningLeavesNativeHomeOff() {
        let (viewModel, spy) = makeViewModel()
        viewModel.setEnabled(true, for: .nativeHome)

        viewModel.isShowingNativeHomeWarning = false

        #expect(spy.stored.isEmpty)
    }

    @Test func turningNativeHomeOffNeedsNoWarning() throws {
        let (viewModel, spy) = makeViewModel()

        viewModel.setEnabled(false, for: .nativeHome)

        #expect(!viewModel.isShowingNativeHomeWarning)
        let stored = try #require(spy.stored.first)
        #expect(stored.0 == .nativeHome)
        #expect(stored.1 == false)
    }

    @Test func otherFeaturesTurnOnWithoutAWarning() throws {
        let (viewModel, spy) = makeViewModel()

        viewModel.setEnabled(true, for: .iosNativeTabBar)

        #expect(!viewModel.isShowingNativeHomeWarning)
        let stored = try #require(spy.stored.first)
        #expect(stored.0 == .iosNativeTabBar)
        #expect(stored.1 == true)
    }
}
