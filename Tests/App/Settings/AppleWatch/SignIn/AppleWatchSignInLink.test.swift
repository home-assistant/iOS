import Foundation
@testable import HomeAssistant
@testable import Shared
import Testing
import WatchConnectivity

/// The way to the watch and back, through a session the test answers itself.
struct AppleWatchSignInLinkTests {
    private final class Session: WCSessionProtocol {
        final class Handle: WCTransferHandle {}
        var delegateProxy: WCSessionDelegate?
        var activationStateProxy: WCSessionActivationState = .activated
        var isReachableProxy = true
        var hasContentPendingProxy = false
        var applicationContextProxy: [String: Any] = [:]
        var receivedApplicationContextProxy: [String: Any] = [:]
        var outstandingUserInfoTransfersProxy: [[String: Any]] = []
        var isPairedProxy = true
        var isWatchAppInstalledProxy = true
        var isComplicationEnabledProxy = false
        var remainingComplicationUserInfoTransfersProxy = 0
        var watchDirectoryURLProxy: URL?
        var answer: ([String: Any]) -> [String: Any] = { _ in [:] }

        func activateProxy() {}
        func sendMessageProxy(
            _ message: [String: Any],
            replyHandler: (([String: Any]) -> Void)?,
            errorHandler: ((Error) -> Void)?
        ) {
            replyHandler?(answer(message))
            // A session that reports twice must not end the wait twice.
            errorHandler?(URLError(.timedOut))
        }

        func updateApplicationContextProxy(_ applicationContext: [String: Any]) throws {}
        func transferUserInfoProxy(_ userInfo: [String: Any]) -> WCTransferHandle { Handle() }
        func transferFileProxy(_ file: URL, metadata: [String: Any]?) -> WCTransferHandle { Handle() }
        func transferCurrentComplicationUserInfoProxy(_ userInfo: [String: Any]) -> WCTransferHandle { Handle() }
    }

    @Test func theWatchSaysHowItIsSignedIn() async {
        let session = Session()
        let states = ["home": "own"]
        session.answer = { message in
            guard message["identifier"] as? String == InteractiveImmediateMessages.watchSignInStates.rawValue else {
                return [:]
            }
            return HAWatchConnectivity.ImmediateMessage(
                identifier: InteractiveImmediateResponses.watchSignInStatesResponse.rawValue,
                content: [WatchContext.signIn.rawValue: states]
            ).jsonRepresentation()
        }
        let answer = await AppleWatchSignInLink.states(over: .init(session: session))
        #expect(answer?[WatchContext.signIn.rawValue] as? [String: String] == states)
        session.isReachableProxy = false
        let none = await AppleWatchSignInLink.states(over: .init(session: session))
        #expect(none == nil)
    }

    private func exchange(_ content: [String: Any]?, isReachable: Bool = true) async throws -> Data {
        let session = Session()
        session.isReachableProxy = isReachable
        session.answer = { message in
            #expect(message["identifier"] as? String == InteractiveImmediateMessages.watchSignIn.rawValue)
            guard let content else { return [:] }
            return HAWatchConnectivity.ImmediateMessage(
                identifier: InteractiveImmediateResponses.watchSignInResponse.rawValue,
                content: content
            ).jsonRepresentation()
        }
        return try await AppleWatchSignInLink.exchange(Data("out".utf8), over: .init(session: session))
    }

    @Test func bringsTheAnswerBack() async throws {
        let data = try await exchange(WatchSignInPayload.sealed(Data("back".utf8)).content)
        #expect(data == Data("back".utf8))
    }

    @Test(arguments: [
        (WatchSignInPayload.Failure.notWaiting, AppleWatchSignInError.unreachable),
        (.otherCode, .otherWatch), (.unsupportedVersion, .updateRequired), (.unknown, .updateRequired),
    ])
    func saysWhyTheWatchDidNotTakeIt(failure: WatchSignInPayload.Failure, error: AppleWatchSignInError) async {
        await #expect(throws: error) { try await exchange(WatchSignInPayload.failure(failure).content) }
    }

    @Test func aWatchAppThatDoesNotKnowTheMessageIsTooOld() async {
        await #expect(throws: AppleWatchSignInError.updateRequired) { try await exchange(nil) }
    }

    @Test func aWatchThatIsAwayIsNotReached() async {
        await #expect(throws: AppleWatchSignInError.unreachable) { try await exchange([:], isReachable: false) }
    }
}
