import AVFoundation
import Combine
import Shared

/// One local output and one Now Playing owner, shared intentionally across app windows.
@MainActor
final class NativeAudioPlayer {
    struct Failure: Error {
        let code: String
        var itemID: String?
    }

    static let shared = NativeAudioPlayer()
    private(set) var owner: String?
    private var sessionID: String?
    private var queue: NativeAudioQueue?
    private var context: (any NativeAudioMediaPreparing)?
    private let player = AVQueuePlayer()
    private var prepared: [ObjectIdentifier: NativeAudioMediaContext.Prepared] = [:]
    private var itemObservations: [ObjectIdentifier: NSKeyValueObservation] = [:]
    private var observations: [NSKeyValueObservation] = []
    private var notifications: [AnyCancellable] = []
    private var timeObserver: Any?
    private var activeID: String?
    private var desiredPlaying = false
    private var interrupted = false
    private var activatedAudio = false
    private var state = "idle"
    private var failure: Failure?
    private var sequence = 0
    private var replacementTicket = UUID()
    private var seekTicket = UUID()
    private let bufferingTimeout: Duration
    private let seekOperation: (AVQueuePlayer, CMTime) async -> Bool
    private var bufferingDeadline: Task<Void, Never>?
    let changes = PassthroughSubject<(state: [String: Any], owner: String), Never>()
    private lazy var systemControls = NativeAudioSystemControls(
        control: { [weak self] action in self?.remote { try self?.control(action) } },
        seek: { [weak self] position in
            Task { @MainActor in await self?.handleSystemSeek(position) }
        }
    )

    init(
        bufferingTimeout: Duration = .seconds(30),
        seekOperation: @escaping (AVQueuePlayer, CMTime) async -> Bool = { await $0.seek(to: $1) }
    ) {
        self.bufferingTimeout = bufferingTimeout
        self.seekOperation = seekOperation
        observations.append(player.observe(\.currentItem, options: [.new]) { [weak self] _, _ in
            Task { @MainActor in self?.currentItemChanged() }
        })
        observations.append(player.observe(\.timeControlStatus, options: [.new]) { [weak self] _, _ in
            Task { @MainActor in self?.timeControlChanged() }
        })
        observations.append(player.observe(\.status, options: [.new]) { [weak self] player, _ in
            Task { @MainActor in
                if player.status == .failed {
                    if let error = player.error as NSError? {
                        Current.Log.error(
                            "Native audio player failed: domain=\(error.domain), code=\(error.code)"
                        )
                    }
                    self?.report(Failure(code: "playback_failed"))
                }
            }
        })
        self.timeObserver = player.addPeriodicTimeObserver(
            forInterval: CMTime(seconds: 1, preferredTimescale: 1), queue: .main
        ) { [weak self] _ in
            Task { @MainActor in
                guard let self, self.sessionID != nil else { return }
                self.publish()
            }
        }
        notifications.append(
            NotificationCenter.default.publisher(for: AVAudioSession.interruptionNotification)
                .receive(on: DispatchQueue.main).sink { [weak self] notification in
                    self?.handleInterruption(notification)
                }
        )
        notifications.append(
            NotificationCenter.default.publisher(for: AVAudioSession.routeChangeNotification)
                .receive(on: DispatchQueue.main).sink { [weak self] notification in
                    if notification.userInfo?[AVAudioSessionRouteChangeReasonKey] as? UInt ==
                        AVAudioSession.RouteChangeReason.oldDeviceUnavailable.rawValue {
                        self?.remote { try self?.control(.pause) }
                    }
                }
        )
        notifications.append(
            NotificationCenter.default.publisher(for: .AVPlayerItemFailedToPlayToEndTime)
                .receive(on: DispatchQueue.main).sink { [weak self] notification in
                    guard let self, let item = notification.object as? AVPlayerItem,
                          player.currentItem === item else { return }
                    let itemID = queue?.currentID ?? "unknown"
                    let error = notification.userInfo?[AVPlayerItemFailedToPlayToEndTimeErrorKey] as? NSError
                        ?? item.error as NSError?
                    if let error {
                        Current.Log.error(
                            "Native audio item failed: item=\(itemID), domain=\(error.domain), code=\(error.code)"
                        )
                    }
                    report(Failure(code: "playback_failed", itemID: queue?.currentID))
                }
        )
    }

    deinit {
        bufferingDeadline?.cancel()
        if let timeObserver { player.removeTimeObserver(timeObserver) }
    }

    func reserveReplacement() -> UUID {
        replacementTicket = UUID()
        return replacementTicket
    }

    func replace(
        _ queue: NativeAudioQueue, owner: String, context: any NativeAudioMediaPreparing,
        autoplay: Bool, ticket: UUID
    ) throws -> [String: Any] {
        guard ticket == replacementTicket else { throw Failure(code: "superseded") }
        let previousOwner = self.owner
        clearItems()
        self.owner = owner
        if let previousOwner, previousOwner != owner {
            sequence += 1
            changes.send((state: snapshot(for: previousOwner), owner: previousOwner))
        }
        self.context = context
        self.queue = queue
        sessionID = UUID().uuidString
        desiredPlaying = autoplay
        interrupted = false
        systemControls.activate()
        rebuildCurrent()
        return snapshot(for: owner)
    }

    func ensureRemoteSession(
        owner: String, context: any NativeAudioMediaPreparing
    ) throws -> [String: Any] {
        if self.owner == owner, sessionID != nil {
            self.context = context
            return snapshot(for: owner)
        }
        guard self.owner == nil || sessionID == nil || (state == "idle" && queue?.items.isEmpty == true) else {
            throw Failure(code: "player_in_use")
        }
        return try replace(
            NativeAudioQueue(items: []), owner: owner, context: context,
            autoplay: false, ticket: reserveReplacement()
        )
    }

    func snapshot(for caller: String) -> [String: Any] {
        guard caller == owner else {
            return [
                "session_id": NSNull(), "sequence": sequence, "queue_revision": 0, "queue_length": 0,
                "state": "idle", "position": 0, "volume": Double(player.volume),
                "can_next": false, "can_previous": false,
            ]
        }
        var value: [String: Any] = [
            "session_id": sessionID as Any? ?? NSNull(), "sequence": sequence,
            "queue_revision": queue?.revision ?? 0, "queue_length": queue?.items.count ?? 0,
            "state": state, "position": position, "volume": Double(player.volume),
            "can_next": queue?.nextItem != nil, "can_previous": queue?.hasPrevious == true,
        ]
        if let entry = queue?.currentItem { value["current_item"] = metadata(entry) }
        if let duration { value["duration"] = duration }
        if let failure {
            var error: [String: Any] = ["code": failure.code, "message": L10n.NativeAudio.playbackError]
            if let itemID = failure.itemID { error["item_id"] = itemID }
            value["error"] = error
        }
        return value
    }

    func handle(_ request: NativeAudioRequest, owner caller: String) async throws -> [String: Any] {
        if case .state = request { return snapshot(for: caller) }
        guard caller == owner else { throw Failure(code: "not_owner") }
        switch request {
        case let .queue(sessionID):
            try checkSession(sessionID)
            return [
                "session_id": sessionID, "revision": queue?.revision ?? 0,
                "items": queue?.items.map(metadata) ?? [], "current_id": queue?.currentID as Any? ?? NSNull(),
            ]
        case let .control(sessionID, action):
            try checkSession(sessionID)
            try control(action)
        case let .playMedia(sessionID, revision, item):
            try checkSession(sessionID)
            try queue?.replace(item, expectedRevision: revision)
            desiredPlaying = true
            interrupted = false
            rebuildCurrent()
        case let .select(sessionID, itemID):
            try checkSession(sessionID)
            try queue?.select(id: itemID)
            rebuildCurrent()
        case let .seek(sessionID, position):
            try checkSession(sessionID)
            try await seek(position)
        case let .volume(sessionID, volume):
            try checkSession(sessionID)
            player.volume = Float(volume)
        default:
            try mutate(request)
        }
        publish()
        return snapshot(for: caller)
    }

    private func mutate(_ request: NativeAudioRequest) throws {
        let previousID = queue?.currentID
        switch request {
        case let .append(sessionID, revision, items):
            try checkSession(sessionID)
            try queue?.append(items, expectedRevision: revision)
        case let .remove(sessionID, revision, ids):
            try checkSession(sessionID)
            try queue?.remove(ids: ids, expectedRevision: revision)
        case let .reorder(sessionID, revision, ids):
            try checkSession(sessionID)
            try queue?.reorder(ids: ids, expectedRevision: revision)
        case let .resource(sessionID, revision, itemID, resource):
            try checkSession(sessionID)
            try queue?.updateResource(id: itemID, resource: resource, expectedRevision: revision)
        default:
            throw NativeAudioRequest.Failure.unsupportedCommand
        }
        if previousID != queue?.currentID || state == "resource_required" {
            rebuildCurrent()
        } else {
            prepareNext()
        }
    }

    private func checkSession(_ sessionID: String) throws {
        guard sessionID == self.sessionID, queue != nil else { throw Failure(code: "stale_session") }
    }

    func stop() {
        replacementTicket = UUID()
        desiredPlaying = false
        interrupted = false
        clearItems()
        queue = nil
        context = nil
        sessionID = nil
        state = "idle"
        failure = nil
        systemControls.deactivate()
        deactivate()
        publish()
    }

    private func stopPlayback() throws {
        replacementTicket = UUID()
        desiredPlaying = false
        interrupted = false
        clearItems()
        guard var queue else {
            stop()
            return
        }
        try queue.clear(expectedRevision: queue.revision)
        self.queue = queue
        state = "idle"
        failure = nil
        deactivate()
        publish()
    }

    private func control(_ action: NativeAudioRequest.Control) throws {
        switch action {
        case .pause:
            desiredPlaying = false
            interrupted = false
            player.pause()
            if player.currentItem != nil, state != "resource_required", state != "error" { state = "paused" }
        case .resume:
            guard queue?.currentItem != nil else { break }
            desiredPlaying = true
            if state == "ended" || state == "error" || state == "resource_required" {
                rebuildCurrent()
            } else {
                try activate()
                player.play()
            }
        case .stop:
            try stopPlayback()
        case .next:
            guard queue?.advance() == true else { throw Failure(code: "no_next_item") }
            rebuildCurrent()
        case .previous:
            guard queue?.previous() == true else { throw Failure(code: "no_previous_item") }
            rebuildCurrent()
        case .unknown:
            throw NativeAudioRequest.Failure.unsupportedCommand
        }
        publish()
    }

    func handleSystemSeek(_ seconds: Double) async {
        do { try await seek(seconds) }
        catch let error as Failure where ["superseded", "seek_failed", "not_seekable"].contains(error.code) {
            Current.Log.warning("Native audio system seek failed: \(error.code)")
        } catch { report(error) }
    }

    private func seek(_ seconds: Double) async throws {
        guard let duration, seconds <= duration, let item = player.currentItem else {
            throw Failure(code: "not_seekable")
        }
        let id = sessionID
        let ticket = UUID()
        seekTicket = ticket
        let completed = await seekOperation(player, CMTime(seconds: seconds, preferredTimescale: 600))
        guard sessionID == id, player.currentItem === item, seekTicket == ticket else {
            throw Failure(code: "superseded")
        }
        guard completed else { throw Failure(code: "seek_failed") }
        publish()
    }

    private func rebuildCurrent() {
        clearItems()
        failure = nil
        guard let entry = queue?.currentItem, let context else {
            state = "idle"
            deactivate()
            publish()
            return
        }
        do {
            Current.Log.info("Native audio preparing item: \(entry.id), autoplay=\(desiredPlaying)")
            let ready = try context.prepare(entry)
            activeID = ready.id
            retain(ready)
            player.insert(ready.item, after: nil)
            state = desiredPlaying ? "buffering" : "paused"
            prepareNext()
            if desiredPlaying {
                try activate()
                player.play()
            }
            publish()
        } catch { report(error) }
    }

    private func prepareNext() {
        let current = player.currentItem
        let next = queue?.nextItem
        for item in player.items() where item !== current {
            let key = ObjectIdentifier(item)
            if prepared[key]?.id == next?.id, prepared[key]?.resource == next?.resource { return }
            player.remove(item)
            prepared.removeValue(forKey: key)?.cancel()
            itemObservations.removeValue(forKey: key)
        }
        // Expiring addresses are resolved at the transition, never optimistically fetched after expiry.
        guard let next, let resource = next.resource, resource.expiresAt == nil,
              let current, let context else { return }
        do {
            let ready = try context.prepare(next)
            retain(ready)
            player.insert(ready.item, after: current)
        } catch {
            let error = error as? Failure ?? Failure(code: "next_resource_unavailable", itemID: next.id)
            failure = error
            Current.Log.warning("Native audio could not prepare next item: \(error.code)")
        }
    }

    private func retain(_ ready: NativeAudioMediaContext.Prepared) {
        let key = ObjectIdentifier(ready.item)
        let id = ready.id
        prepared[key] = ready
        itemObservations[key] = ready.item.observe(\.status, options: [.initial, .new]) { [weak self] item, _ in
            Task { @MainActor in
                guard let self, self.prepared[key]?.item === item, item.status == .failed else { return }
                if self.player.currentItem === item {
                    if let error = item.error as NSError? {
                        Current.Log.error(
                            "Native audio item failed: item=\(id), domain=\(error.domain), code=\(error.code)"
                        )
                    }
                    self.report(Failure(code: "playback_failed", itemID: id))
                } else {
                    self.player.remove(item)
                    self.prepared.removeValue(forKey: key)?.cancel()
                    self.itemObservations.removeValue(forKey: key)
                    self.failure = Failure(code: "next_resource_unavailable", itemID: id)
                    self.publish()
                }
            }
        }
    }

    private func currentItemChanged() {
        guard let item = player.currentItem else {
            guard activeID != nil else { return }
            activeID = nil
            if queue?.advance() == true {
                rebuildCurrent()
            } else {
                state = "ended"
                desiredPlaying = false
                deactivate()
                publish()
            }
            return
        }
        guard let ready = prepared[ObjectIdentifier(item)] else { return }
        if queue?.currentID != ready.id {
            do { try queue?.select(id: ready.id) }
            catch { report(error); return }
            activeID = ready.id
            failure = nil
            for (key, old) in prepared where old.item !== item {
                if !player.items().contains(where: { $0 === old.item }) {
                    old.cancel()
                    prepared.removeValue(forKey: key)
                    itemObservations.removeValue(forKey: key)
                }
            }
            prepareNext()
        }
        timeControlChanged()
    }

    private func timeControlChanged() {
        guard player.currentItem != nil, state != "error", state != "resource_required" else { return }
        let previousState = state
        switch player.timeControlStatus {
        case .playing: state = "playing"
        case .waitingToPlayAtSpecifiedRate: state = "buffering"
        case .paused: state = "paused"
        @unknown default: state = "paused"
        }
        if state == "buffering", desiredPlaying, let item = player.currentItem {
            if bufferingDeadline == nil {
                bufferingDeadline = Task { [weak self] in
                    do { try await Task.sleep(for: self?.bufferingTimeout ?? .seconds(30)) }
                    catch { return }
                    guard let self, player.currentItem === item, desiredPlaying,
                          player.timeControlStatus == .waitingToPlayAtSpecifiedRate else { return }
                    bufferingDeadline = nil
                    report(Failure(code: "playback_timeout", itemID: queue?.currentID))
                }
            }
        } else {
            bufferingDeadline?.cancel()
            bufferingDeadline = nil
        }
        if previousState != state || state == "buffering" {
            Current.Log.info(
                "Native audio time control: state=\(state), item=\(queue?.currentID ?? "unknown"), " +
                    "item_status=\(player.currentItem?.status.rawValue ?? -1)"
            )
        }
        publish()
    }

    private var position: Double {
        let seconds = player.currentTime().seconds
        return seconds.isFinite ? max(0, seconds) : 0
    }

    private var duration: Double? {
        guard let seconds = player.currentItem?.duration.seconds, seconds.isFinite, seconds > 0 else { return nil }
        return seconds
    }

    private func metadata(_ entry: NativeAudioQueueItem) -> [String: Any] {
        var value: [String: Any] = ["id": entry.id, "title": entry.title]
        if let artist = entry.artist { value["artist"] = artist }
        if let album = entry.album { value["album"] = album }
        return value
    }

    private func clearItems() {
        bufferingDeadline?.cancel()
        bufferingDeadline = nil
        activeID = nil
        player.pause()
        player.removeAllItems()
        itemObservations.removeAll()
        prepared.values.forEach { $0.cancel() }
        prepared.removeAll()
    }

    private func activate() throws {
        let audioSession = AVAudioSession.sharedInstance()
        if audioSession.category == .record {
            throw Failure(code: "audio_session_in_use", itemID: queue?.currentID)
        }
        if audioSession.category == .playAndRecord || audioSession.category == .multiRoute {
            // A recording-capable session may be owned by Assist or a camera.
            activatedAudio = false
            try audioSession.setActive(true)
        } else {
            try audioSession.setCategory(.playback, mode: .default)
            try audioSession.setActive(true)
            activatedAudio = true
        }
    }

    private func deactivate() {
        guard activatedAudio else { return }
        guard AVAudioSession.sharedInstance().category == .playback else {
            activatedAudio = false
            return
        }
        do {
            try AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
            activatedAudio = false
        } catch {
            Current.Log.error("Native audio session deactivation failed: \((error as NSError).code)")
        }
    }

    private func handleInterruption(_ notification: Notification) {
        guard let type = notification.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt else { return }
        if type == AVAudioSession.InterruptionType.began.rawValue {
            interrupted = desiredPlaying
            player.pause()
            if player.currentItem != nil, state != "resource_required", state != "error" { state = "paused" }
            publish()
        } else if type == AVAudioSession.InterruptionType.ended.rawValue {
            let options = notification.userInfo?[AVAudioSessionInterruptionOptionKey] as? UInt ?? 0
            let resume = interrupted && desiredPlaying &&
                AVAudioSession.InterruptionOptions(rawValue: options).contains(.shouldResume)
            interrupted = false
            if resume {
                remote { try control(.resume) }
            } else {
                desiredPlaying = false
            }
        }
    }

    private func remote(_ operation: () throws -> Void) {
        do { try operation() }
        catch { report(error) }
    }

    private func report(_ error: Error) {
        bufferingDeadline?.cancel()
        bufferingDeadline = nil
        let failure = error as? Failure ?? Failure(code: "playback_failed", itemID: queue?.currentID)
        self.failure = failure
        state = failure.code == "resource_required" ? "resource_required" : "error"
        if state == "error" { desiredPlaying = false }
        player.pause()
        prepared.values.forEach { $0.cancel() }
        deactivate()
        Current.Log.error("Native audio stopped: \(failure.code)")
        publish()
    }

    private func publish() {
        sequence += 1
        systemControls.update(
            entry: queue?.currentItem, position: position, duration: duration, playing: state == "playing",
            canNext: queue?.nextItem != nil, canPrevious: queue?.hasPrevious == true
        )
        if let owner {
            let state = snapshot(for: owner)
            changes.send((state: state, owner: owner))
        }
    }
}
