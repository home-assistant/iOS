@testable import HomeAssistant
@testable import Shared
import XCTest

/// The controller stores the callbacks its frontend was wired with, and the model holds the controller,
/// so a callback that held the model would keep both alive after their window closed.
@MainActor
final class HomeAssistantViewModelFrontendWiringTests: XCTestCase {
    func testAControllerBuiltFromTheFrontendViewDoesNotKeepItsModelAlive() {
        weak var droppedModel: HomeAssistantViewModel?
        var controller: WebViewController?
        // UIKit autoreleases during init, so drain before asserting.
        autoreleasepool {
            let viewModel = HomeAssistantViewModel(server: .fake())
            droppedModel = viewModel
            let built = viewModel.makeFrontendView().makeWebViewController()
            viewModel.handleWebViewController(built)
            controller = built
        }

        XCTAssertNil(droppedModel)
        XCTAssertEqual(controller?.isRetired, true, "a model that goes retires the controller it still holds")
    }

    func testTheModelIsReleasedWithItsControllerOnceNothingElseHoldsEither() {
        weak var droppedModel: HomeAssistantViewModel?
        weak var droppedController: WebViewController?
        autoreleasepool {
            let viewModel = HomeAssistantViewModel(server: .fake())
            droppedModel = viewModel
            viewModel.ensureWebViewController()
            droppedController = viewModel.webViewController
        }

        XCTAssertNil(droppedModel)
        XCTAssertNil(droppedController)
    }

    func testTheFrontendViewReportsItsControllerToTheModel() throws {
        let sut = HomeAssistantViewModel(server: .fake())
        let frontendView = sut.makeFrontendView()
        let controller = frontendView.makeWebViewController()

        try XCTUnwrap(frontendView.onWebViewController)(controller)

        XCTAssertIdentical(sut.webViewController, controller)
    }

    func testTheControllerResetsTheFrontendThroughItsModel() throws {
        let sut = HomeAssistantViewModel(server: .fake())
        let controller = sut.makeFrontendView().makeWebViewController()
        sut.handleWebViewController(controller)
        let resetID = sut.webViewResetID

        try XCTUnwrap(controller.resetFrontendAction)()

        XCTAssertNil(sut.webViewController)
        XCTAssertNotEqual(sut.webViewResetID, resetID)
        XCTAssertTrue(controller.isRetired)
    }
}
