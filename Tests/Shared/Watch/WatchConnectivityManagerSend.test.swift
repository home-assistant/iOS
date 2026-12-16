import Foundation
@testable import Shared
import Testing
import WatchConnectivity

/// The send entry points of `WatchConnectivityManager` refuse early, with the matching error, when
/// there is no session, it isn't activated, or the counterpart can't be reached right now.
struct WatchConnectivityManagerSendTests {
    private final class Handle: WCTransferHandle {}

    private final class FakeSession: WCSessionProtocol {
        var delegateProxy: WCSessionDelegate?
        var activationStateProxy: WCSessionActivationState = .activated
        var isReachableProxy = true
        var hasContentPendingProxy = false
        var applicationContextProxy: [String: Any] = [:]
        var receivedApplicationContextProxy: [String: Any] = [:]
        var outstandingUserInfoTransfersProxy: [[String: Any]] = []
        var isPairedProxy = true
        var isWatchAppInstalledProxy = true
        var isComplicationEnabledProxy = true
        var remainingComplicationUserInfoTransfersProxy = 3
        var watchDirectoryURLProxy: URL?

        private(set) var sentMessages: [[String: Any]] = []
        private(set) var files: [URL] = []
        private(set) var complicationTransfers: [(Handle, [String: Any])] = []

        func activateProxy() {}

        func sendMessageProxy(
            _ message: [String: Any],
            replyHandler: (([String: Any]) -> Void)?,
            errorHandler: ((Error) -> Void)?
        ) {
            sentMessages.append(message)
        }

        func updateApplicationContextProxy(_ applicationContext: [String: Any]) throws {}
        func transferUserInfoProxy(_ userInfo: [String: Any]) -> WCTransferHandle { Handle() }

        func transferFileProxy(_ file: URL, metadata: [String: Any]?) -> WCTransferHandle {
            files.append(file)
            return Handle()
        }

        func transferCurrentComplicationUserInfoProxy(_ userInfo: [String: Any]) -> WCTransferHandle {
            let handle = Handle()
            complicationTransfers.append((handle, userInfo))
            return handle
        }
    }

    private final class Box<T>: @unchecked Sendable {
        var value: T?
    }

    private func connectivityError(_ error: Error?) -> HAWatchConnectivity.ConnectivityError? {
        error as? HAWatchConnectivity.ConnectivityError
    }

    @Test func anImmediateMessageNeedsAReachableCounterpart() {
        let session = FakeSession()
        session.isReachableProxy = false
        let manager = WatchConnectivityManager(session: session)
        let failure = Box<Error>()

        manager.send(HAWatchConnectivity.ImmediateMessage(identifier: "ping")) { failure.value = $0 }

        guard case .notReachable = connectivityError(failure.value) else {
            Issue.record("expected notReachable, got \(String(describing: failure.value))")
            return
        }
        #expect(session.sentMessages.isEmpty)
    }

    @Test func anOversizedImmediateMessageIsStillHandedToTheSession() {
        let session = FakeSession()
        let manager = WatchConnectivityManager(session: session)
        let large = String(repeating: "x", count: WatchMessageSizeLimits.interactiveMessage + 1)

        manager.send(HAWatchConnectivity.ImmediateMessage(identifier: "large", content: ["blob": large]))

        #expect(session.sentMessages.count == 1)
    }

    @Test func blobsNeedAnActivatedSession() {
        let blob = HAWatchConnectivity.Blob(identifier: "blob", content: Data([1, 2, 3]))

        let unsupported = Box<Result<Void, Error>>()
        WatchConnectivityManager(session: nil).transfer(blob) { unsupported.value = $0 }
        guard case let .failure(error) = unsupported.value, case .sessionNotSupported = connectivityError(error) else {
            Issue.record("expected sessionNotSupported")
            return
        }

        let session = FakeSession()
        session.activationStateProxy = .inactive
        let inactive = Box<Result<Void, Error>>()
        WatchConnectivityManager(session: session).transfer(blob) { inactive.value = $0 }
        guard case let .failure(error) = inactive.value, case .sessionNotActivated = connectivityError(error) else {
            Issue.record("expected sessionNotActivated")
            return
        }
        #expect(session.files.isEmpty)
    }

    @Test func complicationTransfersNeedAnActivatedSessionAndReportTheRemainingBudget() {
        let info = HAWatchConnectivity.ComplicationInfo(content: ["requestedAt": 1])

        let unsupported = Box<Result<Int, Error>>()
        WatchConnectivityManager(session: nil).transfer(info) { unsupported.value = $0 }
        guard case let .failure(error) = unsupported.value, case .sessionNotSupported = connectivityError(error) else {
            Issue.record("expected sessionNotSupported")
            return
        }

        let session = FakeSession()
        session.activationStateProxy = .notActivated
        let manager = WatchConnectivityManager(session: session)
        let inactive = Box<Result<Int, Error>>()
        manager.transfer(info) { inactive.value = $0 }
        guard case let .failure(error) = inactive.value, case .sessionNotActivated = connectivityError(error) else {
            Issue.record("expected sessionNotActivated")
            return
        }

        session.activationStateProxy = .activated
        let delivered = Box<Result<Int, Error>>()
        manager.transfer(info) { delivered.value = $0 }
        guard let handle = session.complicationTransfers.first?.0 else {
            Issue.record("expected the transfer to reach the session")
            return
        }
        manager.resolveComplicationTransfer(handle, error: nil)
        guard case let .success(remaining) = delivered.value else {
            Issue.record("expected the transfer to complete")
            return
        }
        #expect(remaining == 3)
    }

    @Test func refusalsDescribeThemselvesAndCompareByCase() {
        let unsupported = HAWatchConnectivity.ConnectivityError.payloadUnsupportedTypes
        #expect(unsupported.errorDescription == "The message payload contains non-property-list values")
        #expect(unsupported == .payloadUnsupportedTypes)
        #expect(unsupported != .notReachable)
    }
}
