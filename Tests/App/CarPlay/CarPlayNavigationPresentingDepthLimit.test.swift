import CarPlay
@testable import HomeAssistant
import XCTest

/// CarPlay raises past five stacked templates, which takes the app down, so pushes that would get
/// there are refused instead.
final class CarPlayNavigationPresentingDepthLimitTests: XCTestCase {
    private var navigator: FakeCarPlayNavigator!

    override func setUp() {
        super.setUp()
        navigator = FakeCarPlayNavigator()
    }

    override func tearDown() {
        navigator = nil
        super.tearDown()
    }

    private func template(_ title: String) -> CPListTemplate {
        CPListTemplate(title: title, sections: [])
    }

    func testPushesWhileTheStackHasRoom() {
        var outcome: (Bool, Error?)?
        let accepted = navigator.pushTemplateWithinDepthLimit(template("one"), animated: false) { outcome = ($0, $1) }

        XCTAssertTrue(accepted)
        XCTAssertEqual(navigator.pushedTemplates.count, 1)
        XCTAssertEqual(outcome?.0, true)
        XCTAssertNil(outcome?.1)
    }

    /// CarPlay's answer is waited for on the main thread, behind the images it is still taking in.
    func testTheStackIsOnlyReadWhenItMayBeFull() {
        for index in 0 ..< FakeCarPlayNavigator.maximumTemplateDepth - 1 {
            navigator.pushTemplateWithinDepthLimit(template("\(index)"), animated: false)
        }
        XCTAssertEqual(navigator.templatesReadCount, 0)

        navigator.pushTemplateWithinDepthLimit(template("last"), animated: false)
        XCTAssertEqual(navigator.templatesReadCount, 1)
    }

    /// Each tab has a stack of its own, and only the one on screen is told.
    func testTheStackOfOneTabSaysNothingAboutAnother() {
        for index in 0 ..< FakeCarPlayNavigator.maximumTemplateDepth {
            navigator.pushTemplateWithinDepthLimit(template("\(index)"), animated: false)
        }
        let full = navigator.replaceStack(with: [template("other tab")])
        XCTAssertTrue(navigator.pushTemplateWithinDepthLimit(template("other page"), animated: false))
        navigator.replaceStack(with: full)

        XCTAssertFalse(navigator.pushTemplateWithinDepthLimit(template("one too many"), animated: false))
    }

    func testRefusesTheTemplateThatWouldExceedTheLimit() {
        for index in 0 ..< FakeCarPlayNavigator.maximumTemplateDepth {
            navigator.pushTemplateWithinDepthLimit(template("\(index)"), animated: false)
        }
        XCTAssertEqual(navigator.templates.count, FakeCarPlayNavigator.maximumTemplateDepth)

        var outcome: (Bool, Error?)?
        let accepted = navigator.pushTemplateWithinDepthLimit(template("one too many"), animated: false) {
            outcome = ($0, $1)
        }

        XCTAssertFalse(accepted)
        XCTAssertEqual(navigator.pushedTemplates.count, FakeCarPlayNavigator.maximumTemplateDepth)
        XCTAssertEqual(outcome?.0, false)
        XCTAssertNil(outcome?.1)
    }

    func testPoppingMakesRoomAgain() {
        for index in 0 ..< FakeCarPlayNavigator.maximumTemplateDepth {
            navigator.pushTemplateWithinDepthLimit(template("\(index)"), animated: false)
        }
        navigator.popTemplate(animated: false, completion: nil)

        navigator.pushTemplateWithinDepthLimit(template("after pop"), animated: false)

        XCTAssertEqual(navigator.pushedTemplates.count, FakeCarPlayNavigator.maximumTemplateDepth + 1)
        XCTAssertEqual(navigator.templates.count, FakeCarPlayNavigator.maximumTemplateDepth)
    }

    func testRefusesATemplateAlreadyOnTheStack() {
        let repeated = template("repeated")
        navigator.pushTemplateWithinDepthLimit(repeated, animated: false)

        var outcome: (Bool, Error?)?
        let accepted = navigator.pushTemplateWithinDepthLimit(repeated, animated: false) { outcome = ($0, $1) }

        XCTAssertFalse(accepted)
        XCTAssertEqual(navigator.pushedTemplates.count, 1)
        XCTAssertEqual(outcome?.0, false)
        XCTAssertNil(outcome?.1)
    }

    func testRefusesAPushWhileAnotherIsInFlight() {
        navigator.defersPushCompletion = true
        XCTAssertTrue(navigator.pushTemplateWithinDepthLimit(template("first"), animated: true))

        var outcome: (Bool, Error?)?
        let accepted = navigator.pushTemplateWithinDepthLimit(template("second"), animated: true) {
            outcome = ($0, $1)
        }
        navigator.finishPendingPushes()

        XCTAssertFalse(accepted)
        XCTAssertEqual(outcome?.0, false)
        XCTAssertNil(outcome?.1)
        XCTAssertEqual(navigator.pushedTemplates.count, 1)
        XCTAssertEqual(navigator.templates.count, 1)
    }

    func testRefusesATemplateStillBeingPushed() {
        navigator.defersPushCompletion = true
        let repeated = template("repeated")
        navigator.pushTemplateWithinDepthLimit(repeated, animated: true)

        let accepted = navigator.pushTemplateWithinDepthLimit(repeated, animated: true)

        XCTAssertFalse(accepted)
        XCTAssertEqual(navigator.pushedTemplates.count, 1)
    }

    func testASettledPushNoLongerBlocksTheNext() {
        navigator.defersPushCompletion = true
        for index in 0 ..< FakeCarPlayNavigator.maximumTemplateDepth - 1 {
            navigator.pushTemplateWithinDepthLimit(template("\(index)"), animated: true)
            navigator.finishPendingPushes()
        }

        let accepted = navigator.pushTemplateWithinDepthLimit(template("last"), animated: true)
        navigator.finishPendingPushes()

        XCTAssertTrue(accepted)
        XCTAssertEqual(navigator.templates.count, FakeCarPlayNavigator.maximumTemplateDepth)
    }

    func testAFailedPushFreesItsSlotAndReportsTheError() {
        navigator.pushError = NSError(domain: "CarPlay", code: 1)
        for index in 0 ..< FakeCarPlayNavigator.maximumTemplateDepth {
            navigator.pushTemplateWithinDepthLimit(template("\(index)"), animated: false)
        }

        var outcome: (Bool, Error?)?
        let accepted = navigator.pushTemplateWithinDepthLimit(template("after failures"), animated: false) {
            outcome = ($0, $1)
        }

        XCTAssertTrue(accepted)
        XCTAssertEqual(outcome?.0, false)
        XCTAssertNotNil(outcome?.1)
    }

    func testPopToRootKeepsOnlyTheRoot() {
        for index in 0 ..< 3 {
            navigator.pushTemplateWithinDepthLimit(template("\(index)"), animated: false)
        }
        navigator.popToRootTemplate(animated: false, completion: nil)

        XCTAssertEqual(navigator.templates.count, 1)
    }
}
