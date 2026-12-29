@testable import HomeAssistant
@testable import Shared
import XCTest

/// The scene manager keeps the coordinator that registered last, on the Mac also after its window closed,
/// so what the coordinator's hooks reach must not be kept alive by them.
@MainActor
final class AppContainerCoordinatorBindingTests: XCTestCase {
    func testTheHooksReachTheObjectsOfTheScene() {
        let sut = AppContainerCoordinator()
        let state = OnboardingStateObservable()
        let viewModel = ContainerViewModel()
        let appSettings = AppSettingsPresenter()
        let server = Server.fake()

        sut.bind(state: state, viewModel: viewModel, appSettings: appSettings)
        sut.onShowAssistSettings?()
        sut.onOpenServer?(server)
        sut.onShowOnboardingPermissions?(server, [])
        state.onApplyKioskDashboard?()

        XCTAssertNotNil(state.onApplyKioskDashboard)
        XCTAssertEqual(viewModel.presentedSheet?.id, ContainerViewModel.PresentedSheet.assistSettings.id)
        XCTAssertEqual(viewModel.fullScreenCover?.id, "onboardingPermissions")
        XCTAssertEqual(state.screen, .webView(server, initialPath: nil))
        XCTAssertIdentical(sut.settingsPresenter, appSettings)
        XCTAssertIdentical(appSettings.appCoordinator, sut)
    }

    func testABoundCoordinatorKeepsNoneOfTheSceneAlive() {
        let sut = AppContainerCoordinator()
        weak var droppedState: OnboardingStateObservable?
        weak var droppedViewModel: ContainerViewModel?
        weak var droppedAppSettings: AppSettingsPresenter?
        autoreleasepool {
            let state = OnboardingStateObservable()
            let viewModel = ContainerViewModel()
            let appSettings = AppSettingsPresenter()
            droppedState = state
            droppedViewModel = viewModel
            droppedAppSettings = appSettings
            sut.bind(state: state, viewModel: viewModel, appSettings: appSettings)
        }

        XCTAssertNil(droppedState)
        XCTAssertNil(droppedViewModel)
        XCTAssertNil(droppedAppSettings)
        // What is left of the hooks does nothing.
        sut.onSetup?()
        sut.onShowSettings?()
        sut.onShowAssistSettings?()
    }
}
