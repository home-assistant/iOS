import AVFoundation
import Combine
import HAKit
import HAKit_Mocks
@testable import HomeAssistant
@testable import Shared
import XCTest

@MainActor
final class NativeAudioPlayerTests: XCTestCase {
    private final class LocalMedia: NativeAudioMediaPreparing {
        let url: URL
        var failingIDs: Set<String> = []
        private(set) var preparedIDs: [String] = []
        private(set) var preparedURLs: [URL] = []
        private(set) var preparedItems: [AVPlayerItem] = []

        init(url: URL) { self.url = url }

        func prepare(_ entry: NativeAudioQueueItem) throws -> NativeAudioMediaContext.Prepared {
            guard let resource = entry.resource, !resource.isExpired(at: Date()) else {
                throw NativeAudioPlayer.Failure(code: "resource_required", itemID: entry.id)
            }
            if failingIDs.contains(entry.id) {
                throw NSError(domain: "NativeAudioPlayerTests", code: 1)
            }
            preparedIDs.append(entry.id)
            preparedURLs.append(resource.url)
            let item = AVPlayerItem(url: url)
            preparedItems.append(item)
            return .init(id: entry.id, resource: resource, item: item, loader: nil)
        }
    }

    private final class RemoteTransport: NativeAudioRemoteTransport {
        private enum SendFailure: Error { case state }

        var isAuthorized: Bool { !closed }
        var receive: (([String: Any]) -> Void)?
        var result: (([String: Any]) -> Void)?
        var stateBlocked: (() -> Void)?
        var blockNextState = false
        var failStateReports = false
        var blockedState: CheckedContinuation<Void, Never>?
        private(set) var closed = false

        func serverBaseURL() async -> URL? { URL(string: "https://ha.example") }

        func connect(sessionID: String, receive: @escaping ([String: Any]) -> Void) async throws {
            self.receive = receive
            receive(["type": "ready", "channel_id": "test-channel"])
        }

        func send(type: String, payload: [String: Any]) async throws {
            if type == "mobile_app/native_audio_state", blockNextState {
                blockNextState = false
                await withCheckedContinuation { continuation in
                    blockedState = continuation
                    stateBlocked?()
                }
            }
            if type == "mobile_app/native_audio_state", failStateReports {
                throw SendFailure.state
            }
            if type == "mobile_app/native_audio_result" { result?(payload) }
        }

        func close() {
            closed = true
            blockedState?.resume()
            blockedState = nil
        }
    }

    private final class StalledMedia: NSObject, NativeAudioMediaPreparing, AVAssetResourceLoaderDelegate {
        func prepare(_ entry: NativeAudioQueueItem) throws -> NativeAudioMediaContext.Prepared {
            guard let resource = entry.resource else {
                throw NativeAudioPlayer.Failure(code: "resource_required", itemID: entry.id)
            }
            let asset = AVURLAsset(url: URL(string: "ha-test://media/track.wav")!)
            asset.resourceLoader.setDelegate(self, queue: .main)
            return .init(id: entry.id, resource: resource, item: AVPlayerItem(asset: asset), loader: nil)
        }

        func resourceLoader(
            _ resourceLoader: AVAssetResourceLoader,
            shouldWaitForLoadingOfRequestedResource loadingRequest: AVAssetResourceLoadingRequest
        ) -> Bool { true }
    }

    func testRemoteSelectsEntry257NativelyAndDoesNotReplayNext() async throws {
        let file = try makeAudioFile()
        addTeardownBlock { try FileManager.default.removeItem(at: file) }
        let player = NativeAudioPlayer()
        let controller = NativeAudioRemoteController(player: player)
        defer { controller.revoke(); player.stop() }
        let queue = try NativeAudioQueue(items: (1 ... 1000).map { entry("entry-\($0)") })
        let state = try player.replace(
            queue, owner: "owner", context: LocalMedia(url: file),
            autoplay: false, ticket: player.reserveReplacement()
        )
        let session = try XCTUnwrap(state["session_id"] as? String)
        let transport = RemoteTransport()
        try await controller.authorize(owner: "owner", sessionID: session, transport: transport)
        let selected = expectation(description: "Native selection acknowledged")
        transport.result = { reply in
            XCTAssertEqual(reply["success"] as? Bool, true)
            XCTAssertEqual(
                ((reply["state"] as? [String: Any])?["current_item"] as? [String: Any])?["id"] as? String,
                "entry-257"
            )
            selected.fulfill()
        }
        transport.receive?(remoteCommand("select", id: "select-257", session: session, payload: [
            "item_id": "entry-257",
        ]))
        await fulfillment(of: [selected], timeout: 5)
        let advanced = expectation(description: "Original and replay acknowledged")
        advanced.expectedFulfillmentCount = 2
        transport.result = { reply in
            XCTAssertEqual(reply["success"] as? Bool, true)
            advanced.fulfill()
        }
        let next = remoteCommand("next", id: "next-once", session: session)
        transport.receive?(next)
        transport.receive?(next)
        await fulfillment(of: [advanced], timeout: 5)
        XCTAssertEqual(
            (player.snapshot(for: "owner")["current_item"] as? [String: Any])?["id"] as? String, "entry-258"
        )
    }

    func testRemoteRejectsExpiredStaleAndUnapprovedCommands() async throws {
        let file = try makeAudioFile()
        addTeardownBlock { try FileManager.default.removeItem(at: file) }
        let player = NativeAudioPlayer()
        let controller = NativeAudioRemoteController(player: player)
        defer { controller.revoke(); player.stop() }
        let initial = try player.replace(
            NativeAudioQueue(items: [entry("a"), entry("b")]),
            owner: "owner", context: LocalMedia(url: file),
            autoplay: false, ticket: player.reserveReplacement()
        )
        let session = try XCTUnwrap(initial["session_id"] as? String)
        let transport = RemoteTransport()
        try await controller.authorize(owner: "owner", sessionID: session, transport: transport)
        let rejected = expectation(description: "Unsafe commands rejected")
        rejected.expectedFulfillmentCount = 4
        var codes: [String] = []
        transport.result = { reply in
            XCTAssertEqual(reply["success"] as? Bool, false)
            codes.append(reply["error"] as? String ?? "missing_error")
            rejected.fulfill()
        }
        var expired = remoteCommand("next", id: "expired", session: session)
        expired["expires_at"] = Date().timeIntervalSince1970 - 1
        transport.receive?(expired)
        var stale = remoteCommand("next", id: "stale", session: session)
        stale["expected_revision"] = 2
        transport.receive?(stale)
        transport.receive?(remoteCommand("next", id: "wrong-session", session: "another-session"))
        transport.receive?(remoteCommand("queue/replace", id: "unapproved", session: session))
        await fulfillment(of: [rejected], timeout: 5)
        XCTAssertEqual(codes, ["expired_command", "stale_queue", "stale_session", "unsupported_command"])
        XCTAssertEqual((player.snapshot(for: "owner")["current_item"] as? [String: Any])?["id"] as? String, "a")
    }

    func testRemoteRejectsReusedCommandIDWithDifferentContents() async throws {
        let file = try makeAudioFile()
        addTeardownBlock { try FileManager.default.removeItem(at: file) }
        let player = NativeAudioPlayer()
        let controller = NativeAudioRemoteController(player: player)
        defer { controller.revoke(); player.stop() }
        let state = try player.replace(
            NativeAudioQueue(items: [entry("a"), entry("b")]),
            owner: "owner", context: LocalMedia(url: file),
            autoplay: false, ticket: player.reserveReplacement()
        )
        let session = try XCTUnwrap(state["session_id"] as? String)
        let transport = RemoteTransport()
        try await controller.authorize(owner: "owner", sessionID: session, transport: transport)

        let first = expectation(description: "First command advances the queue")
        transport.result = { reply in
            XCTAssertEqual(reply["success"] as? Bool, true)
            first.fulfill()
        }
        var command = remoteCommand("next", id: "same-id", session: session)
        transport.receive?(command)
        await fulfillment(of: [first], timeout: 5)

        let rejected = expectation(description: "Different command with the same ID is rejected")
        transport.result = { reply in
            XCTAssertEqual(reply["success"] as? Bool, false)
            XCTAssertEqual(reply["error"] as? String, "command_id_reused")
            rejected.fulfill()
        }
        command["type"] = "previous"
        transport.receive?(command)
        await fulfillment(of: [rejected], timeout: 5)
        XCTAssertEqual((player.snapshot(for: "owner")["current_item"] as? [String: Any])?["id"] as? String, "b")
    }

    func testRemoteAuthorizationFailsClosedWhenInitialStateCannotBeReported() async throws {
        let player = NativeAudioPlayer()
        let controller = NativeAudioRemoteController(player: player)
        defer { controller.revoke(); player.stop() }
        let state = try player.ensureRemoteSession(
            owner: "owner", context: LocalMedia(url: URL(fileURLWithPath: "/unused.wav"))
        )
        let session = try XCTUnwrap(state["session_id"] as? String)
        let failing = RemoteTransport()
        failing.failStateReports = true
        do {
            try await controller.authorize(owner: "owner", sessionID: session, transport: failing)
            XCTFail("The remote channel must not remain authorized without an initial state")
        } catch let error as NativeAudioPlayer.Failure {
            XCTAssertEqual(error.code, "remote_state_failed")
        }
        XCTAssertTrue(failing.closed)

        let retry = RemoteTransport()
        try await controller.authorize(owner: "owner", sessionID: session, transport: retry)
        XCTAssertFalse(retry.closed)
    }

    func testConcurrentRemoteAuthorizationsBothWaitForInitialState() async throws {
        let player = NativeAudioPlayer()
        let controller = NativeAudioRemoteController(player: player)
        defer { controller.revoke(); player.stop() }
        let state = try player.ensureRemoteSession(
            owner: "owner", context: LocalMedia(url: URL(fileURLWithPath: "/unused.wav"))
        )
        let session = try XCTUnwrap(state["session_id"] as? String)
        let transport = RemoteTransport()
        let blocked = expectation(description: "Initial state report is in flight")
        transport.blockNextState = true
        transport.stateBlocked = { blocked.fulfill() }

        let first = Task {
            do {
                try await controller.authorize(owner: "owner", sessionID: session, transport: transport)
                return true
            } catch {
                return false
            }
        }
        await fulfillment(of: [blocked], timeout: 30)
        let blockedState = try XCTUnwrap(transport.blockedState)

        let secondStarted = expectation(description: "Second authorization started")
        let second = Task {
            secondStarted.fulfill()
            do {
                try await controller.authorize(owner: "owner", sessionID: session, transport: RemoteTransport())
                return true
            } catch {
                return false
            }
        }
        await fulfillment(of: [secondStarted], timeout: 30)
        await Task.yield()
        transport.failStateReports = true
        transport.blockedState = nil
        blockedState.resume()
        let firstSucceeded = await first.value
        let secondSucceeded = await second.value
        XCTAssertFalse(firstSucceeded)
        XCTAssertFalse(secondSucceeded)
        XCTAssertTrue(transport.closed)
    }

    func testConcurrentRemoteAuthorizationsSucceedAfterInitialState() async throws {
        let player = NativeAudioPlayer()
        let controller = NativeAudioRemoteController(player: player)
        defer { controller.revoke(); player.stop() }
        let state = try player.ensureRemoteSession(
            owner: "owner", context: LocalMedia(url: URL(fileURLWithPath: "/unused.wav"))
        )
        let session = try XCTUnwrap(state["session_id"] as? String)
        let transport = RemoteTransport()
        let blocked = expectation(description: "Initial state report is in flight")
        transport.blockNextState = true
        transport.stateBlocked = { blocked.fulfill() }
        let first = Task {
            try await controller.authorize(owner: "owner", sessionID: session, transport: transport)
        }
        await fulfillment(of: [blocked], timeout: 5)
        let continuation = try XCTUnwrap(transport.blockedState)
        let secondStarted = expectation(description: "Second authorization started")
        let second = Task {
            secondStarted.fulfill()
            try await controller.authorize(owner: "owner", sessionID: session, transport: RemoteTransport())
        }
        await fulfillment(of: [secondStarted], timeout: 5)
        transport.blockedState = nil
        continuation.resume()
        try await first.value
        try await second.value
        XCTAssertFalse(transport.closed)
    }

    func testPausingIdleRemoteSessionKeepsItIdle() async throws {
        let player = NativeAudioPlayer()
        defer { player.stop() }
        let state = try player.ensureRemoteSession(
            owner: "owner", context: LocalMedia(url: URL(fileURLWithPath: "/unused.wav"))
        )
        let session = try XCTUnwrap(state["session_id"] as? String)
        XCTAssertEqual(state["state"] as? String, "idle")
        let paused = try await player.handle(.control(sessionID: session, action: .pause), owner: "owner")
        XCTAssertEqual(paused["state"] as? String, "idle")
    }

    func testSystemSeekSupersededByTrackChangeDoesNotFailNewTrack() async throws {
        let file = try makeAudioFile(sampleCount: 160_000)
        addTeardownBlock { try FileManager.default.removeItem(at: file) }
        let seekStarted = expectation(description: "System seek is in progress")
        var pendingSeek: CheckedContinuation<Bool, Never>?
        let player = NativeAudioPlayer(seekOperation: { _, _ in
            await withCheckedContinuation { continuation in
                pendingSeek = continuation
                seekStarted.fulfill()
            }
        })
        defer {
            pendingSeek?.resume(returning: false)
            player.stop()
        }
        let initial = try player.replace(
            NativeAudioQueue(items: [entry("a"), entry("b")]),
            owner: "owner", context: LocalMedia(url: file),
            autoplay: false, ticket: player.reserveReplacement()
        )
        let session = try XCTUnwrap(initial["session_id"] as? String)
        for _ in 0 ..< 500 where player.snapshot(for: "owner")["duration"] == nil {
            try await Task.sleep(for: .milliseconds(10))
        }
        _ = try XCTUnwrap(player.snapshot(for: "owner")["duration"] as? Double)
        let seek = Task { await player.handleSystemSeek(0) }
        await fulfillment(of: [seekStarted], timeout: 5)
        let continuation = try XCTUnwrap(pendingSeek)
        _ = try await player.handle(.select(sessionID: session, itemID: "b"), owner: "owner")
        pendingSeek = nil
        continuation.resume(returning: false)
        await seek.value

        let state = player.snapshot(for: "owner")
        XCTAssertEqual((state["current_item"] as? [String: Any])?["id"] as? String, "b")
        XCTAssertNotEqual(state["state"] as? String, "error")
        XCTAssertNil(state["error"])
    }

    func testInterruptedSystemSeekDoesNotFailSubsequentSeek() async throws {
        let file = try makeAudioFile(sampleCount: 160_000)
        addTeardownBlock { try FileManager.default.removeItem(at: file) }
        let firstStarted = expectation(description: "First system seek is in progress")
        let secondStarted = expectation(description: "Second system seek is in progress")
        var pendingSeeks: [CheckedContinuation<Bool, Never>] = []
        let player = NativeAudioPlayer(seekOperation: { _, _ in
            await withCheckedContinuation { continuation in
                pendingSeeks.append(continuation)
                if pendingSeeks.count == 1 { firstStarted.fulfill() }
                else { secondStarted.fulfill() }
            }
        })
        defer {
            pendingSeeks.forEach { $0.resume(returning: false) }
            player.stop()
        }
        _ = try player.replace(
            NativeAudioQueue(items: [entry("a")]), owner: "owner", context: LocalMedia(url: file),
            autoplay: false, ticket: player.reserveReplacement()
        )
        for _ in 0 ..< 500 where player.snapshot(for: "owner")["duration"] == nil {
            try await Task.sleep(for: .milliseconds(10))
        }
        _ = try XCTUnwrap(player.snapshot(for: "owner")["duration"] as? Double)
        let first = Task { await player.handleSystemSeek(0) }
        await fulfillment(of: [firstStarted], timeout: 5)
        let second = Task { await player.handleSystemSeek(1) }
        await fulfillment(of: [secondStarted], timeout: 5)
        guard pendingSeeks.count == 2 else { return }
        pendingSeeks.removeFirst().resume(returning: false)
        await first.value
        pendingSeeks.removeFirst().resume(returning: true)
        await second.value

        let state = player.snapshot(for: "owner")
        XCTAssertNotEqual(state["state"] as? String, "error")
        XCTAssertNil(state["error"])
    }

    func testFailedSystemSeekDoesNotStopPlaybackAndExplicitSeekStillFails() async throws {
        let file = try makeAudioFile(sampleCount: 160_000)
        addTeardownBlock { try FileManager.default.removeItem(at: file) }
        let player = NativeAudioPlayer(seekOperation: { _, _ in false })
        defer { player.stop() }
        let initial = try player.replace(
            NativeAudioQueue(items: [entry("a")]), owner: "owner", context: LocalMedia(url: file),
            autoplay: false, ticket: player.reserveReplacement()
        )
        let session = try XCTUnwrap(initial["session_id"] as? String)
        for _ in 0 ..< 500 where player.snapshot(for: "owner")["duration"] == nil {
            try await Task.sleep(for: .milliseconds(10))
        }
        _ = try XCTUnwrap(player.snapshot(for: "owner")["duration"] as? Double)
        await player.handleSystemSeek(0)
        XCTAssertNotEqual(player.snapshot(for: "owner")["state"] as? String, "error")
        do {
            _ = try await player.handle(.seek(sessionID: session, position: 0), owner: "owner")
            XCTFail("An explicit seek must report its failure")
        } catch let error as NativeAudioPlayer.Failure {
            XCTAssertEqual(error.code, "seek_failed")
        }
    }

    func testResumingEmptyQueueDoesNotChangeAudioSessionCategory() async throws {
        let audioSession = AVAudioSession.sharedInstance()
        let category = audioSession.category
        let mode = audioSession.mode
        let options = audioSession.categoryOptions
        let player = NativeAudioPlayer()
        addTeardownBlock {
            player.stop()
            try audioSession.setCategory(category, mode: mode, options: options)
        }
        try audioSession.setCategory(.ambient, mode: .default)
        let state = try player.ensureRemoteSession(
            owner: "owner", context: LocalMedia(url: URL(fileURLWithPath: "/unused.wav"))
        )
        let session = try XCTUnwrap(state["session_id"] as? String)
        _ = try await player.handle(.control(sessionID: session, action: .resume), owner: "owner")
        XCTAssertEqual(audioSession.category, .ambient)
    }

    func testNativePlaybackDoesNotReplaceRecordingAudioSessionCategory() throws {
        let file = try makeAudioFile(sampleCount: 160_000)
        let audioSession = AVAudioSession.sharedInstance()
        let category = audioSession.category
        let mode = audioSession.mode
        let options = audioSession.categoryOptions
        let player = NativeAudioPlayer()
        addTeardownBlock {
            player.stop()
            try audioSession.setActive(false, options: .notifyOthersOnDeactivation)
            try audioSession.setCategory(category, mode: mode, options: options)
            try FileManager.default.removeItem(at: file)
        }
        try audioSession.setCategory(.playAndRecord, mode: .default)
        try audioSession.setActive(true)
        let state = try player.replace(
            NativeAudioQueue(items: [entry("a")]), owner: "owner", context: LocalMedia(url: file),
            autoplay: true, ticket: player.reserveReplacement()
        )
        XCTAssertEqual(audioSession.category, .playAndRecord)
        XCTAssertNotEqual(state["state"] as? String, "error")
        player.stop()
        XCTAssertEqual(audioSession.category, .playAndRecord)
    }

    func testNativePlaybackDoesNotReplaceRecordOnlyAudioSession() throws {
        let file = try makeAudioFile(sampleCount: 160_000)
        let audioSession = AVAudioSession.sharedInstance()
        let category = audioSession.category
        let mode = audioSession.mode
        let options = audioSession.categoryOptions
        let player = NativeAudioPlayer()
        addTeardownBlock {
            player.stop()
            try audioSession.setActive(false, options: .notifyOthersOnDeactivation)
            try audioSession.setCategory(category, mode: mode, options: options)
            try FileManager.default.removeItem(at: file)
        }
        try audioSession.setCategory(.record, mode: .default)
        try audioSession.setActive(true)
        let state = try player.replace(
            NativeAudioQueue(items: [entry("a")]), owner: "owner", context: LocalMedia(url: file),
            autoplay: true, ticket: player.reserveReplacement()
        )
        XCTAssertEqual(audioSession.category, .record)
        XCTAssertEqual((state["error"] as? [String: Any])?["code"] as? String, "audio_session_in_use")
    }

    func testInterruptionPreservesResourceRequiredAndAllowsResourceRecovery() async throws {
        let file = try makeAudioFile()
        addTeardownBlock { try FileManager.default.removeItem(at: file) }
        let player = NativeAudioPlayer()
        defer { player.stop() }
        let context = LocalMedia(url: file)
        let initial = try player.replace(
            NativeAudioQueue(items: [entry("a", resource: false)]),
            owner: "owner", context: context, autoplay: true, ticket: player.reserveReplacement()
        )
        let session = try XCTUnwrap(initial["session_id"] as? String)
        XCTAssertEqual(initial["state"] as? String, "resource_required")
        let notified = expectation(description: "Interruption was processed")
        let subscription = player.changes.sink { _ in notified.fulfill() }
        NotificationCenter.default.post(
            name: AVAudioSession.interruptionNotification, object: nil,
            userInfo: [AVAudioSessionInterruptionTypeKey: AVAudioSession.InterruptionType.began.rawValue]
        )
        await fulfillment(of: [notified], timeout: 30)
        subscription.cancel()
        XCTAssertEqual(player.snapshot(for: "owner")["state"] as? String, "resource_required")

        let resource = try XCTUnwrap(entry("a").resource)
        _ = try await player.handle(
            .resource(sessionID: session, revision: 1, itemID: "a", resource: resource), owner: "owner"
        )
        XCTAssertEqual(context.preparedIDs, ["a"])
    }

    func testIdleSessionCanTransferToAnotherServer() throws {
        let player = NativeAudioPlayer()
        defer { player.stop() }
        let context = LocalMedia(url: URL(fileURLWithPath: "/unused.wav"))
        let first = try player.ensureRemoteSession(owner: "server-a", context: context)
        let second = try player.ensureRemoteSession(owner: "server-b", context: context)
        XCTAssertNotEqual(first["session_id"] as? String, second["session_id"] as? String)
        XCTAssertEqual(player.owner, "server-b")
        XCTAssertEqual(second["state"] as? String, "idle")
    }

    func testReplacingOwnerPublishesIdleStateToPreviousOwner() throws {
        let player = NativeAudioPlayer()
        defer { player.stop() }
        let context = LocalMedia(url: URL(fileURLWithPath: "/unused.wav"))
        _ = try player.replace(
            NativeAudioQueue(items: [entry("a", resource: false)]),
            owner: "owner-a", context: context, autoplay: false, ticket: player.reserveReplacement()
        )
        var oldOwnerStates: [[String: Any]] = []
        let subscription = player.changes.sink { change in
            if change.owner == "owner-a" { oldOwnerStates.append(change.state) }
        }
        _ = try player.replace(
            NativeAudioQueue(items: [entry("b", resource: false)]),
            owner: "owner-b", context: context, autoplay: false, ticket: player.reserveReplacement()
        )
        XCTAssertEqual(oldOwnerStates.last?["state"] as? String, "idle")
        XCTAssertNil(oldOwnerStates.last?["current_item"])
        withExtendedLifetime(subscription) {}
    }

    func testFailurePreparingNextItemDoesNotPreventSkippingIt() async throws {
        let file = try makeAudioFile()
        addTeardownBlock { try FileManager.default.removeItem(at: file) }
        let context = LocalMedia(url: file)
        context.failingIDs = ["b"]
        let player = NativeAudioPlayer()
        defer { player.stop() }
        let state = try player.replace(
            NativeAudioQueue(items: [entry("a"), entry("b"), entry("c")]),
            owner: "owner", context: context,
            autoplay: false, ticket: player.reserveReplacement()
        )
        let session = try XCTUnwrap(state["session_id"] as? String)
        XCTAssertEqual((state["current_item"] as? [String: Any])?["id"] as? String, "a")
        XCTAssertEqual((state["error"] as? [String: Any])?["code"] as? String, "next_resource_unavailable")
        XCTAssertEqual((state["error"] as? [String: Any])?["item_id"] as? String, "b")

        let failed = try await player.handle(.control(sessionID: session, action: .next), owner: "owner")
        XCTAssertEqual(failed["state"] as? String, "error")
        XCTAssertEqual((failed["current_item"] as? [String: Any])?["id"] as? String, "b")
        let recovered = try await player.handle(.control(sessionID: session, action: .next), owner: "owner")
        XCTAssertEqual((recovered["current_item"] as? [String: Any])?["id"] as? String, "c")
        XCTAssertNil(recovered["error"])
    }

    func testRemotePlayMediaStartsFromIdleStopKeepsChannelAndReplacementRevokesIt() async throws {
        let file = try makeAudioFile()
        addTeardownBlock { try FileManager.default.removeItem(at: file) }
        let player = NativeAudioPlayer()
        let controller = NativeAudioRemoteController(player: player)
        defer { controller.revoke(); player.stop() }
        let context = LocalMedia(url: file)
        let initial = try player.ensureRemoteSession(owner: "owner", context: context)
        let session = try XCTUnwrap(initial["session_id"] as? String)
        let transport = RemoteTransport()
        try await controller.authorize(owner: "owner", sessionID: session, transport: transport)
        let started = expectation(description: "Remote media starts from an empty queue")
        transport.result = { reply in
            XCTAssertEqual(reply["success"] as? Bool, true)
            let state = reply["state"] as? [String: Any]
            XCTAssertEqual(state?["session_id"] as? String, session)
            XCTAssertEqual(
                (state?["current_item"] as? [String: Any])?["id"] as? String, "remote-track"
            )
            started.fulfill()
        }
        transport.receive?(remoteCommand("play_media", id: "play-1", session: session, payload: [
            "item": [
                "id": "remote-track",
                "title": "Remote Track",
                "resource": [
                    "url": "https://media.example/track.wav",
                    "mime_type": "audio/wav",
                ],
            ],
        ]))
        await fulfillment(of: [started], timeout: 5)
        XCTAssertFalse(transport.closed)

        let stopped = expectation(description: "Stopping leaves the authorized player idle")
        transport.result = { reply in
            XCTAssertEqual(reply["success"] as? Bool, true)
            let state = reply["state"] as? [String: Any]
            XCTAssertEqual(state?["session_id"] as? String, session)
            XCTAssertEqual(state?["queue_length"] as? Int, 0)
            XCTAssertEqual(state?["state"] as? String, "idle")
            stopped.fulfill()
        }
        transport.receive?(remoteCommand(
            "stop", id: "stop-1", session: session, revision: 2
        ))
        await fulfillment(of: [stopped], timeout: 5)
        XCTAssertFalse(transport.closed)

        let resumed = expectation(description: "A later desktop selection can play")
        transport.result = { reply in
            XCTAssertEqual(reply["success"] as? Bool, true)
            resumed.fulfill()
        }
        transport.receive?(remoteCommand("play_media", id: "play-2", session: session, revision: 3, payload: [
            "item": [
                "id": "remote-track-2",
                "title": "Second Remote Track",
                "resource": [
                    "url": "https://media.example/second.wav",
                    "mime_type": "audio/wav",
                ],
            ],
        ]))
        await fulfillment(of: [resumed], timeout: 5)
        XCTAssertFalse(transport.closed)
        XCTAssertEqual(
            (player.snapshot(for: "owner")["current_item"] as? [String: Any])?["id"] as? String,
            "remote-track-2"
        )
        _ = try player.replace(
            NativeAudioQueue(items: [entry("local-track")]),
            owner: "owner",
            context: context,
            autoplay: false,
            ticket: player.reserveReplacement()
        )
        XCTAssertTrue(transport.closed)
    }

    func testRemoteServerPathUsesCurrentServerAndPreservesSignature() async throws {
        let file = try makeAudioFile()
        addTeardownBlock { try FileManager.default.removeItem(at: file) }
        let player = NativeAudioPlayer()
        let controller = NativeAudioRemoteController(player: player)
        defer { controller.revoke(); player.stop() }
        let context = LocalMedia(url: file)
        let initial = try player.ensureRemoteSession(owner: "owner", context: context)
        let session = try XCTUnwrap(initial["session_id"] as? String)
        let transport = RemoteTransport()
        try await controller.authorize(owner: "owner", sessionID: session, transport: transport)
        let result = expectation(description: "Relative media request acknowledged")
        transport.result = { reply in
            XCTAssertEqual(reply["success"] as? Bool, true)
            result.fulfill()
        }
        transport.receive?(remoteCommand("play_media", id: "server-path", session: session, payload: [
            "item": [
                "id": "track",
                "title": "Track",
                "resource": ["server_path": "/media/track.wav?authSig=test", "mime_type": "audio/wav"],
            ],
        ]))
        await fulfillment(of: [result], timeout: 5)
        XCTAssertEqual(context.preparedURLs, [URL(string: "https://ha.example/media/track.wav?authSig=test")!])
    }

    func testRemoteServerPathRejectsOriginChangesAndAmbiguousResources() throws {
        for path in ["//evil.example/track.wav", "/\\evil.example/track.wav", "/track.wav#fragment"] {
            let data = remoteCommand("play_media", id: "bad-path", session: "session", payload: [
                "item": [
                    "id": "track", "title": "Track",
                    "resource": ["server_path": path, "mime_type": "audio/wav"],
                ],
            ])
            XCTAssertThrowsError(try NativeAudioRemoteCommand(
                data, channelID: "test-channel", now: Date(), serverBaseURL: URL(string: "https://ha.example")!
            ))
        }
        let data = remoteCommand("play_media", id: "ambiguous", session: "session", payload: [
            "item": [
                "id": "track", "title": "Track",
                "resource": [
                    "server_path": "/track.wav", "url": "https://evil.example/track.wav",
                    "mime_type": "audio/wav",
                ],
            ],
        ])
        XCTAssertThrowsError(try NativeAudioRemoteCommand(
            data, channelID: "test-channel", now: Date(), serverBaseURL: URL(string: "https://ha.example")!
        ))
    }

    func testRemoteResultWaitsForEarlierStateReport() async throws {
        let player = NativeAudioPlayer()
        let controller = NativeAudioRemoteController(player: player)
        defer { controller.revoke(); player.stop() }
        let state = try player.ensureRemoteSession(
            owner: "owner",
            context: LocalMedia(url: URL(fileURLWithPath: "/unused"))
        )
        let session = try XCTUnwrap(state["session_id"] as? String)
        let transport = RemoteTransport()
        try await controller.authorize(owner: "owner", sessionID: session, transport: transport)
        let blocked = expectation(description: "Previous state is in flight")
        transport.blockNextState = true
        transport.stateBlocked = { blocked.fulfill() }
        _ = try await player.handle(.volume(sessionID: session, volume: 0.5), owner: "owner")
        await fulfillment(of: [blocked], timeout: 5)

        let early = expectation(description: "Result does not overtake state")
        early.isInverted = true
        let result = expectation(description: "Result delivered after state")
        transport.result = { _ in early.fulfill(); result.fulfill() }
        transport.receive?(remoteCommand("pause", id: "pause", session: session))
        await fulfillment(of: [early], timeout: 0.3)
        transport.result = { _ in result.fulfill() }
        transport.blockedState?.resume()
        transport.blockedState = nil
        await fulfillment(of: [result], timeout: 5)
    }

    func testStalledPlaybackReportsTimeout() async throws {
        let player = NativeAudioPlayer(bufferingTimeout: .milliseconds(200))
        let context = StalledMedia()
        defer { player.stop() }
        let timedOut = expectation(description: "Stalled playback reports an error")
        let subscription = player.changes.sink { change in
            if (change.state["error"] as? [String: Any])?["code"] as? String == "playback_timeout" {
                timedOut.fulfill()
            }
        }
        _ = try player.replace(
            NativeAudioQueue(items: [entry("stalled")]), owner: "owner", context: context,
            autoplay: true, ticket: player.reserveReplacement()
        )
        await fulfillment(of: [timedOut], timeout: 10)
        withExtendedLifetime(subscription) {}
    }

    func testNativeQueueAdvancesWithoutAnyWebpageCallback() async throws {
        let file = try makeAudioFile()
        addTeardownBlock { try FileManager.default.removeItem(at: file) }
        let context = LocalMedia(url: file)
        let player = NativeAudioPlayer()
        defer { player.stop() }
        let ended = expectation(description: "Native playback finished both queue entries")
        var observedSecond = false
        let subscription = player.changes.sink { change in
            if (change.state["current_item"] as? [String: Any])?["id"] as? String == "b" {
                observedSecond = true
            }
            if change.state["state"] as? String == "ended" { ended.fulfill() }
        }
        let queue = try NativeAudioQueue(items: [entry("a"), entry("b")])
        _ = try player.replace(
            queue, owner: "owner", context: context, autoplay: true, ticket: player.reserveReplacement()
        )
        await fulfillment(of: [ended], timeout: 30)
        XCTAssertTrue(observedSecond)
        XCTAssertEqual(context.preparedIDs, ["a", "b"])
        withExtendedLifetime(subscription) {}
    }

    func testInterruptionPausesAndResumesWhenSystemAllowsIt() async throws {
        let file = try makeAudioFile(sampleCount: 80000)
        addTeardownBlock { try FileManager.default.removeItem(at: file) }
        let player = NativeAudioPlayer()
        defer { player.stop() }
        let playing = expectation(description: "Audio started")
        let interrupted = expectation(description: "Audio paused for interruption")
        let resumed = expectation(description: "Audio resumed when allowed")
        let interruptedAgain = expectation(description: "Audio paused for another interruption")
        let unexpectedResume = expectation(description: "Audio does not resume without system permission")
        unexpectedResume.isInverted = true
        let manuallyResumed = expectation(description: "Audio can be resumed manually")
        var phase = 0
        let subscription = player.changes.sink { change in
            let state = change.state["state"] as? String
            if phase == 0, state == "playing" {
                phase = 1
                playing.fulfill()
            } else if phase == 1, state == "paused" {
                phase = 2
                interrupted.fulfill()
            } else if phase == 3, state == "playing" {
                phase = 4
                resumed.fulfill()
            } else if phase == 4, state == "paused" {
                phase = 5
                interruptedAgain.fulfill()
            } else if phase == 6, state == "playing" {
                unexpectedResume.fulfill()
            } else if phase == 7, state == "playing" {
                phase = 8
                manuallyResumed.fulfill()
            }
        }
        let initial = try player.replace(
            NativeAudioQueue(items: [entry("a")]), owner: "owner", context: LocalMedia(url: file),
            autoplay: true, ticket: player.reserveReplacement()
        )
        let session = try XCTUnwrap(initial["session_id"] as? String)
        await fulfillment(of: [playing], timeout: 10)
        NotificationCenter.default.post(
            name: AVAudioSession.interruptionNotification, object: nil,
            userInfo: [AVAudioSessionInterruptionTypeKey: AVAudioSession.InterruptionType.began.rawValue]
        )
        await fulfillment(of: [interrupted], timeout: 5)
        phase = 3
        NotificationCenter.default.post(
            name: AVAudioSession.interruptionNotification, object: nil,
            userInfo: [
                AVAudioSessionInterruptionTypeKey: AVAudioSession.InterruptionType.ended.rawValue,
                AVAudioSessionInterruptionOptionKey: AVAudioSession.InterruptionOptions.shouldResume.rawValue,
            ]
        )
        await fulfillment(of: [resumed], timeout: 10)
        NotificationCenter.default.post(
            name: AVAudioSession.interruptionNotification, object: nil,
            userInfo: [AVAudioSessionInterruptionTypeKey: AVAudioSession.InterruptionType.began.rawValue]
        )
        await fulfillment(of: [interruptedAgain], timeout: 5)
        phase = 6
        NotificationCenter.default.post(
            name: AVAudioSession.interruptionNotification, object: nil,
            userInfo: [AVAudioSessionInterruptionTypeKey: AVAudioSession.InterruptionType.ended.rawValue]
        )
        await fulfillment(of: [unexpectedResume], timeout: 0.3)
        XCTAssertEqual(player.snapshot(for: "owner")["state"] as? String, "paused")
        phase = 7
        _ = try await player.handle(.control(sessionID: session, action: .resume), owner: "owner")
        await fulfillment(of: [manuallyResumed], timeout: 10)
        withExtendedLifetime(subscription) {}
    }

    func testPlaybackFailureNotificationOnlyStopsTheCurrentItem() async throws {
        let file = try makeAudioFile(sampleCount: 80000)
        addTeardownBlock { try FileManager.default.removeItem(at: file) }
        let context = LocalMedia(url: file)
        let player = NativeAudioPlayer()
        defer { player.stop() }
        let failed = expectation(description: "The current item reports playback failure")
        let subscription = player.changes.sink { change in
            if (change.state["error"] as? [String: Any])?["code"] as? String == "playback_failed" {
                failed.fulfill()
            }
        }
        _ = try player.replace(
            NativeAudioQueue(items: [entry("a")]), owner: "owner", context: context,
            autoplay: false, ticket: player.reserveReplacement()
        )
        let unrelated = AVPlayerItem(url: file)
        NotificationCenter.default.post(name: .AVPlayerItemFailedToPlayToEndTime, object: unrelated)
        try await Task.sleep(for: .milliseconds(200))
        XCTAssertNil(player.snapshot(for: "owner")["error"])
        let current = try XCTUnwrap(context.preparedItems.first)
        NotificationCenter.default.post(
            name: .AVPlayerItemFailedToPlayToEndTime, object: current,
            userInfo: [AVPlayerItemFailedToPlayToEndTimeErrorKey: NSError(domain: "test", code: 1)]
        )
        await fulfillment(of: [failed], timeout: 5)
        let state = player.snapshot(for: "owner")
        XCTAssertEqual(state["state"] as? String, "error")
        XCTAssertEqual((state["error"] as? [String: Any])?["item_id"] as? String, "a")
        withExtendedLifetime(subscription) {}
    }

    func testUnpluggingAudioOutputPausesPlayback() async throws {
        let file = try makeAudioFile(sampleCount: 160_000)
        addTeardownBlock { try FileManager.default.removeItem(at: file) }
        let player = NativeAudioPlayer()
        defer { player.stop() }
        let playing = expectation(description: "Audio started")
        let paused = expectation(description: "Audio paused when the old output disappeared")
        var started = false
        var didPause = false
        let subscription = player.changes.sink { change in
            if !started, change.state["state"] as? String == "playing" {
                started = true
                playing.fulfill()
            } else if started, !didPause, change.state["state"] as? String == "paused" {
                didPause = true
                paused.fulfill()
            }
        }
        _ = try player.replace(
            NativeAudioQueue(items: [entry("a")]), owner: "owner", context: LocalMedia(url: file),
            autoplay: true, ticket: player.reserveReplacement()
        )
        await fulfillment(of: [playing], timeout: 10)
        NotificationCenter.default.post(
            name: AVAudioSession.routeChangeNotification, object: nil,
            userInfo: [
                AVAudioSessionRouteChangeReasonKey: AVAudioSession.RouteChangeReason.oldDeviceUnavailable
                    .rawValue,
            ]
        )
        await fulfillment(of: [paused], timeout: 5)
        XCTAssertEqual(player.snapshot(for: "owner")["state"] as? String, "paused")
        withExtendedLifetime(subscription) {}
    }

    func testMissingResourceBlocksAtItsOwnEntryAndRejectsOtherOwners() async throws {
        let file = try makeAudioFile()
        addTeardownBlock { try FileManager.default.removeItem(at: file) }
        let context = LocalMedia(url: file)
        let player = NativeAudioPlayer()
        defer { player.stop() }
        let queue = try NativeAudioQueue(items: [entry("a", resource: false), entry("b", resource: false)])
        let initial = try player.replace(
            queue, owner: "owner", context: context, autoplay: true, ticket: player.reserveReplacement()
        )
        let sessionID = try XCTUnwrap(initial["session_id"] as? String)
        XCTAssertEqual(initial["state"] as? String, "resource_required")
        XCTAssertNil(player.snapshot(for: "another-owner")["current_item"])
        do {
            _ = try await player.handle(.control(sessionID: sessionID, action: .next), owner: "another-owner")
            XCTFail("Another origin must not control this queue")
        } catch let error as NativeAudioPlayer.Failure {
            XCTAssertEqual(error.code, "not_owner")
        }
        let next = try await player.handle(.control(sessionID: sessionID, action: .next), owner: "owner")
        XCTAssertEqual((next["current_item"] as? [String: Any])?["id"] as? String, "b")
        XCTAssertEqual(next["state"] as? String, "resource_required")
        XCTAssertTrue(context.preparedIDs.isEmpty)
    }

    func testThousandEntryQueueOnlyPreparesTheCurrentAndNextResources() throws {
        let file = try makeAudioFile()
        addTeardownBlock { try FileManager.default.removeItem(at: file) }
        let context = LocalMedia(url: file)
        let player = NativeAudioPlayer()
        defer { player.stop() }
        let queue = try NativeAudioQueue(items: (0 ..< 1000).map { entry(String($0)) })
        let state = try player.replace(
            queue, owner: "owner", context: context, autoplay: false, ticket: player.reserveReplacement()
        )
        XCTAssertEqual(state["queue_length"] as? Int, 1000)
        XCTAssertEqual(context.preparedIDs, ["0", "1"])
    }

    func testStopInvalidatesAnInFlightQueueReplacement() throws {
        let context = LocalMedia(url: URL(fileURLWithPath: "/unused.wav"))
        let player = NativeAudioPlayer()
        defer { player.stop() }
        let queue = try NativeAudioQueue(items: [entry("a", resource: false)])
        let ticket = player.reserveReplacement()
        player.stop()
        XCTAssertThrowsError(try player.replace(
            queue, owner: "owner", context: context, autoplay: true, ticket: ticket
        )) { error in
            XCTAssertEqual((error as? NativeAudioPlayer.Failure)?.code, "superseded")
        }
        XCTAssertTrue(context.preparedIDs.isEmpty)
    }

    func testPlayerQueueMutationsPreserveOwnershipAndRevision() async throws {
        let file = try makeAudioFile()
        addTeardownBlock { try FileManager.default.removeItem(at: file) }
        let context = LocalMedia(url: file)
        let player = NativeAudioPlayer()
        defer { player.stop() }
        let initial = try player.replace(
            NativeAudioQueue(items: [entry("a", resource: false), entry("b", resource: false)]),
            owner: "owner", context: context, autoplay: false, ticket: player.reserveReplacement()
        )
        let session = try XCTUnwrap(initial["session_id"] as? String)
        _ = try await player.handle(
            .append(sessionID: session, revision: 1, items: [entry("c", resource: false)]),
            owner: "owner"
        )
        _ = try await player.handle(.reorder(sessionID: session, revision: 2, ids: ["c", "a", "b"]), owner: "owner")
        _ = try await player.handle(.select(sessionID: session, itemID: "a"), owner: "owner")
        let afterRemoval = try await player.handle(.remove(sessionID: session, revision: 3, ids: ["a"]), owner: "owner")
        XCTAssertEqual((afterRemoval["current_item"] as? [String: Any])?["id"] as? String, "b")
        XCTAssertEqual(afterRemoval["queue_revision"] as? Int, 4)

        do {
            _ = try await player.handle(.append(sessionID: session, revision: 3, items: [entry("d")]), owner: "owner")
            XCTFail("An outdated queue revision must be rejected")
        } catch let error as NativeAudioQueueError {
            XCTAssertEqual(error, .staleQueue)
        }
        do {
            _ = try await player.handle(.seek(sessionID: session, position: 1), owner: "owner")
            XCTFail("A missing resource cannot be seeked")
        } catch let error as NativeAudioPlayer.Failure {
            XCTAssertEqual(error.code, "not_seekable")
        }

        let resource = try XCTUnwrap(entry("b").resource)
        _ = try await player.handle(
            .resource(sessionID: session, revision: 4, itemID: "b", resource: resource),
            owner: "owner"
        )
        XCTAssertEqual(context.preparedIDs, ["b"])
        let adjusted = try await player.handle(.volume(sessionID: session, volume: 0.25), owner: "owner")
        XCTAssertEqual(adjusted["volume"] as? Double, 0.25)
        let previous = try await player.handle(.control(sessionID: session, action: .previous), owner: "owner")
        XCTAssertEqual((previous["current_item"] as? [String: Any])?["id"] as? String, "c")
    }

    func testSeekingPreparedAudioUpdatesPositionAndRejectsOutOfRange() async throws {
        let file = try makeAudioFile(sampleCount: 160_000)
        addTeardownBlock { try FileManager.default.removeItem(at: file) }
        let context = LocalMedia(url: file)
        let player = NativeAudioPlayer()
        defer { player.stop() }
        let state = try player.replace(
            NativeAudioQueue(items: [entry("a")]), owner: "owner", context: context,
            autoplay: false, ticket: player.reserveReplacement()
        )
        let session = try XCTUnwrap(state["session_id"] as? String)
        for _ in 0 ..< 500 where player.snapshot(for: "owner")["duration"] == nil {
            try await Task.sleep(for: .milliseconds(10))
        }
        let duration = try XCTUnwrap(player.snapshot(for: "owner")["duration"] as? Double)
        let seeked = try await player.handle(.seek(sessionID: session, position: 5), owner: "owner")
        XCTAssertEqual(try XCTUnwrap(seeked["position"] as? Double), 5, accuracy: 0.1)
        do {
            _ = try await player.handle(.seek(sessionID: session, position: duration + 1), owner: "owner")
            XCTFail("Seeking past the duration must be rejected")
        } catch let error as NativeAudioPlayer.Failure {
            XCTAssertEqual(error.code, "not_seekable")
        }
    }

    func testRemovingPreloadedNextItemPreparesItsSuccessor() async throws {
        let file = try makeAudioFile()
        addTeardownBlock { try FileManager.default.removeItem(at: file) }
        let context = LocalMedia(url: file)
        let player = NativeAudioPlayer()
        defer { player.stop() }
        let state = try player.replace(
            NativeAudioQueue(items: [entry("a"), entry("b"), entry("c")]),
            owner: "owner", context: context,
            autoplay: false, ticket: player.reserveReplacement()
        )
        let session = try XCTUnwrap(state["session_id"] as? String)
        XCTAssertEqual(context.preparedIDs, ["a", "b"])
        let updated = try await player.handle(
            .remove(sessionID: session, revision: 1, ids: ["b"]), owner: "owner"
        )
        XCTAssertEqual((updated["current_item"] as? [String: Any])?["id"] as? String, "a")
        XCTAssertEqual(updated["queue_revision"] as? Int, 2)
        XCTAssertEqual(context.preparedIDs, ["a", "b", "c"])
    }

    func testServerTransportUsesVersionTwoAndRevokesRemovedServer() async throws {
        let previousServers = Current.servers
        let previousCachedApis = Current.cachedApis
        let servers = FakeServerManager()
        let server = servers.addFake()
        Current.servers = servers
        let connection = HAMockConnection()
        let api = HomeAssistantAPI(server: server)
        api.connection = connection
        Current.setCachedApi(api, for: server.identifier)
        let transport = NativeAudioServerTransport(server: server)
        defer {
            transport.close()
            connection.pendingRequests.removeAll()
            connection.pendingSubscriptions.removeAll()
            Current.cachedApis = previousCachedApis
            Current.servers = previousServers
        }

        let disconnected = expectation(description: "Removing the server revokes the channel")
        let connect = Task {
            try await transport.connect(sessionID: "session") { event in
                if event["type"] as? String == "channel_error" { disconnected.fulfill() }
            }
        }
        for _ in 0 ..< 3000 where connection.pendingSubscriptions.isEmpty {
            try await Task.sleep(for: .milliseconds(10))
        }
        let subscription = try XCTUnwrap(connection.pendingSubscriptions.first {
            $0.request.type.command == "mobile_app/native_audio_channel"
        })
        XCTAssertEqual(subscription.request.data["version"] as? Int, 2)
        XCTAssertEqual(subscription.request.data["session_id"] as? String, "session")
        XCTAssertEqual(subscription.request.data["webhook_id"] as? String, server.info.connection.webhookID)
        subscription.handler(subscription.cancellable, .dictionary(["type": "ready", "channel_id": "channel"]))
        try await connect.value

        let send = Task { try await transport.send(type: "mobile_app/native_audio_state", payload: ["state": "paused"])
        }
        for _ in 0 ..< 3000 where connection.pendingRequests.isEmpty {
            try await Task.sleep(for: .milliseconds(10))
        }
        let request = try XCTUnwrap(connection.pendingRequests.first {
            $0.request.type.command == "mobile_app/native_audio_state"
        })
        XCTAssertEqual(request.request.data["channel_id"] as? String, "channel")
        XCTAssertEqual(request.request.data["state"] as? String, "paused")
        request.completion(.success(.empty))
        try await send.value

        let invalidTransport = NativeAudioServerTransport(server: server)
        defer { invalidTransport.close() }
        let invalidConnect = Task { try await invalidTransport.connect(sessionID: "invalid") { _ in } }
        for _ in 0 ..< 3000 where connection.pendingSubscriptions.count < 2 {
            try await Task.sleep(for: .milliseconds(10))
        }
        let invalidSubscription = try XCTUnwrap(connection.pendingSubscriptions.last)
        XCTAssertEqual(invalidSubscription.request.data["session_id"] as? String, "invalid")
        invalidSubscription.handler(invalidSubscription.cancellable, .dictionary(["type": "ready"]))
        do {
            try await invalidConnect.value
            XCTFail("A channel without an identifier must be rejected")
        } catch let error as NativeAudioPlayer.Failure {
            XCTAssertEqual(error.code, "invalid_channel")
        }

        let rejectedTransport = NativeAudioServerTransport(server: server)
        defer { rejectedTransport.close() }
        let rejectedEvent = expectation(description: "A rejected subscription reports channel failure")
        let rejectedConnect = Task {
            try await rejectedTransport.connect(sessionID: "rejected") { event in
                if event["type"] as? String == "channel_error" { rejectedEvent.fulfill() }
            }
        }
        for _ in 0 ..< 3000 where connection.pendingSubscriptions.count < 3 {
            try await Task.sleep(for: .milliseconds(10))
        }
        let rejectedSubscription = try XCTUnwrap(connection.pendingSubscriptions.last)
        XCTAssertEqual(rejectedSubscription.request.data["session_id"] as? String, "rejected")
        rejectedSubscription.initiated(.failure(.internal(debugDescription: "subscription rejected")))
        await fulfillment(of: [rejectedEvent], timeout: 30)
        do {
            try await rejectedConnect.value
            XCTFail("A rejected subscription must not connect")
        } catch let error as HAError {
            XCTAssertEqual(error, .internal(debugDescription: "subscription rejected"))
        }

        let timeoutSend = Task {
            try await transport.send(type: "mobile_app/native_audio_state", payload: ["state": "timeout"])
        }
        for _ in 0 ..< 3000 where connection.pendingRequests.filter({
            $0.request.type.command == "mobile_app/native_audio_state"
        }).count < 2 {
            try await Task.sleep(for: .milliseconds(10))
        }
        let timeoutRequest = try XCTUnwrap(connection.pendingRequests.last {
            $0.request.type.command == "mobile_app/native_audio_state"
        })
        XCTAssertEqual(timeoutRequest.request.data["state"] as? String, "timeout")
        do {
            try await timeoutSend.value
            XCTFail("A state report without a response must time out")
        } catch let error as NativeAudioPlayer.Failure {
            XCTAssertEqual(error.code, "remote_response_timeout")
        }
        XCTAssertTrue(timeoutRequest.cancellable.wasCancelled)

        let pendingSend = Task {
            try await transport.send(type: "mobile_app/native_audio_state", payload: ["state": "playing"])
        }
        for _ in 0 ..< 3000 where connection.pendingRequests.filter({
            $0.request.type.command == "mobile_app/native_audio_state"
        }).count < 3 {
            try await Task.sleep(for: .milliseconds(10))
        }
        let pendingRequest = try XCTUnwrap(connection.pendingRequests.last {
            $0.request.type.command == "mobile_app/native_audio_state"
        })
        XCTAssertEqual(pendingRequest.request.data["state"] as? String, "playing")
        servers.remove(identifier: server.identifier)
        transport.serversDidChange(servers)
        await fulfillment(of: [disconnected], timeout: 30)
        do {
            try await pendingSend.value
            XCTFail("Removing the server must cancel an in-flight state report")
        } catch let error as NativeAudioPlayer.Failure {
            XCTAssertEqual(error.code, "superseded")
        }
        XCTAssertFalse(transport.isAuthorized)
        XCTAssertTrue(subscription.cancellable.wasCancelled)
        XCTAssertTrue(pendingRequest.cancellable.wasCancelled)
        let missingBaseURL = await transport.serverBaseURL()
        XCTAssertNil(missingBaseURL)
        do {
            try await transport.send(type: "mobile_app/native_audio_state", payload: [:])
            XCTFail("A removed server must not accept state reports")
        } catch let error as NativeAudioPlayer.Failure {
            XCTAssertEqual(error.code, "server_unavailable")
        }
        do {
            try await transport.connect(sessionID: "removed") { _ in }
            XCTFail("A removed server must not open a channel")
        } catch let error as NativeAudioPlayer.Failure {
            XCTAssertEqual(error.code, "server_unavailable")
        }
    }

    private func entry(_ id: String, resource: Bool = true) -> NativeAudioQueueItem {
        .init(
            id: id, title: id, artist: nil, album: nil,
            resource: resource ? .init(
                url: URL(string: "https://media.example/\(id).wav")!, mimeType: "audio/wav", expiresAt: nil
            ) : nil
        )
    }

    private func remoteCommand(
        _ type: String, id: String, session: String, revision: Int = 1,
        payload: [String: Any] = [:]
    ) -> [String: Any] {
        [
            "type": type, "command_id": id, "channel_id": "test-channel",
            "session_id": session, "expected_revision": revision,
            "expires_at": Date().timeIntervalSince1970 + 10, "payload": payload,
        ]
    }

    private func makeAudioFile(sampleCount: Int = 1600) throws -> URL {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".wav")
        var data = Data()
        func text(_ text: String) { data.append(contentsOf: text.utf8) }
        func integer(_ value: some FixedWidthInteger) {
            var value = value.littleEndian
            withUnsafeBytes(of: &value) { data.append(contentsOf: $0) }
        }
        text("RIFF")
        integer(UInt32(36 + sampleCount * 2))
        text("WAVEfmt ")
        integer(UInt32(16))
        integer(UInt16(1))
        integer(UInt16(1))
        integer(UInt32(8000))
        integer(UInt32(16000))
        integer(UInt16(2))
        integer(UInt16(16))
        text("data")
        integer(UInt32(sampleCount * 2))
        data.append(Data(repeating: 0, count: sampleCount * 2))
        try data.write(to: url)
        return url
    }
}
