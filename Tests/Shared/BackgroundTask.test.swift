import Foundation
import PromiseKit
@testable import Shared
import UIKit
import XCTest

class HomeAssistantBackgroundTaskTests: XCTestCase {
    enum TestError: Error {
        case any
    }

    func testExpiredDeliversError() {
        let expectedIdentifier = 123_456
        let expectedRemaining: TimeInterval = 456

        let wrappingExpectation = expectation(description: "wrapping")
        let endExpectation = expectation(description: "endBackgroundTask")
        var expire: (() -> Void)?

        let promise: Promise<String> = HomeAssistantBackgroundTask.execute(
            withName: "name",
            beginBackgroundTask: { inName, inExpire -> (Int, TimeInterval) in
                XCTAssertEqual(inName, "name")
                expire = inExpire
                return (expectedIdentifier, expectedRemaining)
            }, endBackgroundTask: { (inIdentifier: Int) in
                if inIdentifier == expectedIdentifier {
                    endExpectation.fulfill()
                } else {
                    XCTFail("should not have called with identifier \(inIdentifier)")
                }
            }, wrapping: { givenRemaining in
                XCTAssertEqual(givenRemaining, expectedRemaining)
                wrappingExpectation.fulfill()
                return .value("hello!")
            }
        )

        expire?()

        // it still needs to tell to end the task
        wait(for: [endExpectation, wrappingExpectation], timeout: 10.0)

        XCTAssertThrowsError(try hang(promise)) { error in
            XCTAssertEqual(error as? BackgroundTaskError, BackgroundTaskError.outOfTime)
        }
    }

    func testExpiredUIKitTaskEndsItsIdentifier() {
        var expire: (() -> Void)?
        var ended: [UIBackgroundTaskIdentifier] = []
        let pending = Promise<String>.pending()

        let promise: Promise<String> = HomeAssistantBackgroundTask.execute(
            withName: "name",
            beginBackgroundTask: { _, inExpire -> (UIBackgroundTaskIdentifier?, TimeInterval?) in
                expire = inExpire
                return (UIBackgroundTaskIdentifier(rawValue: 7), nil)
            }, endBackgroundTask: { ended.append($0) },
            wrapping: { _ in pending.promise }
        )

        expire?()

        XCTAssertThrowsError(try hang(promise)) { error in
            XCTAssertEqual(error as? BackgroundTaskError, BackgroundTaskError.outOfTime)
        }
        XCTAssertEqual(ended, [UIBackgroundTaskIdentifier(rawValue: 7)])
        pending.resolver.fulfill("late")
    }

    func testExpiredTaskWithoutIdentifierEndsNothing() {
        var expire: (() -> Void)?
        var ended: [Int] = []
        let pending = Promise<String>.pending()

        let promise: Promise<String> = HomeAssistantBackgroundTask.execute(
            withName: "name",
            beginBackgroundTask: { _, inExpire -> (Int?, TimeInterval?) in
                expire = inExpire
                return (nil, nil)
            }, endBackgroundTask: { ended.append($0) },
            wrapping: { _ in pending.promise }
        )

        expire?()

        XCTAssertThrowsError(try hang(promise)) { error in
            XCTAssertEqual(error as? BackgroundTaskError, BackgroundTaskError.outOfTime)
        }
        XCTAssertTrue(ended.isEmpty)
        pending.resolver.fulfill("late")
    }

    func testRejectedDeliversError() {
        let (underlyingPromise, underlyingSeal) = Promise<String>.pending()

        let endExpectedIdentifier = 123_456
        let expectedRemaining: TimeInterval = 456

        let wrappingExpectation = expectation(description: "wrapping")

        let endExpectation = expectation(description: "endBackgroundTask")

        let promise: Promise<String> = HomeAssistantBackgroundTask.execute(
            withName: "name",
            beginBackgroundTask: { inName, _ -> (Int, TimeInterval) in
                XCTAssertEqual(inName, "name")
                return (endExpectedIdentifier, expectedRemaining)
            }, endBackgroundTask: { (inIdentifier: Int) in
                if inIdentifier == endExpectedIdentifier {
                    endExpectation.fulfill()
                } else {
                    XCTFail("should not have called with identifier \(inIdentifier)")
                }
            }, wrapping: { givenRemaining in
                XCTAssertEqual(givenRemaining, expectedRemaining)
                wrappingExpectation.fulfill()
                return underlyingPromise
            }
        )

        underlyingSeal.reject(TestError.any)

        // it still needs to tell to end the task
        wait(for: [endExpectation, wrappingExpectation], timeout: 10.0)

        XCTAssertThrowsError(try hang(promise)) { error in
            XCTAssertEqual(error as? TestError, TestError.any)
        }
    }

    func testFulfilledDeliversValue() throws {
        let (underlyingPromise, underlyingSeal) = Promise<String>.pending()

        let expectedIdentifier = 123_456
        let expectedRemaining: TimeInterval = 456

        let wrappingExpectation = expectation(description: "wrapping")
        let endExpectation = expectation(description: "endBackgroundTask")

        let promise: Promise<String> = HomeAssistantBackgroundTask.execute(
            withName: "name",
            beginBackgroundTask: { inName, _ -> (Int, TimeInterval) in
                XCTAssertEqual(inName, "name")
                return (expectedIdentifier, expectedRemaining)
            }, endBackgroundTask: { (inIdentifier: Int) in
                if inIdentifier == expectedIdentifier {
                    endExpectation.fulfill()
                } else {
                    XCTFail("should not have called with identifier \(inIdentifier)")
                }
            }, wrapping: { givenRemaining in
                XCTAssertEqual(givenRemaining, expectedRemaining)
                wrappingExpectation.fulfill()
                return underlyingPromise
            }
        )

        underlyingSeal.fulfill("dogs")

        // it still needs to tell to end the task
        wait(for: [endExpectation, wrappingExpectation], timeout: 10.0)

        XCTAssertEqual(try hang(promise), "dogs")
    }

    func testDeniedAssertionSkipsWorkThatRequiresIt() {
        var didRunWork = false

        let promise: Promise<String> = HomeAssistantBackgroundTask.execute(
            withName: "name",
            beginBackgroundTask: { _, _ -> (Int?, TimeInterval?) in (nil, nil) },
            endBackgroundTask: { (_: Int) in XCTFail("nothing to end") },
            requiresAssertion: true,
            wrapping: { _ in
                didRunWork = true
                return .value("hello!")
            }
        )

        XCTAssertThrowsError(try hang(promise)) { error in
            XCTAssertEqual(error as? BackgroundTaskError, BackgroundTaskError.denied)
        }
        XCTAssertFalse(didRunWork)
    }

    func testDeniedAssertionStillRunsWorkThatDoesNotRequireIt() {
        let promise: Promise<String> = HomeAssistantBackgroundTask.execute(
            withName: "name",
            beginBackgroundTask: { _, _ -> (Int?, TimeInterval?) in (nil, nil) },
            endBackgroundTask: { (_: Int) in XCTFail("nothing to end") },
            wrapping: { _ in .value("hello!") }
        )

        XCTAssertEqual(try hang(promise), "hello!")
    }

    func testProcessInfoRunnerRunsRequiredWorkOnceTheActivityIsGranted() {
        let promise: Promise<String> = ProcessInfoBackgroundTaskRunner()(
            withName: "name",
            requiringAssertion: true,
            wrapping: { _ in .value("granted") }
        )

        XCTAssertEqual(try hang(promise), "granted")
    }
}
