import Combine
import HAKit
import UIKit

/// Follows a server's connection for the app's own pages, and says how long it has been away.
///
/// A connection drops and comes back all the time: the app comes to the front, the phone changes
/// network. So a drop says nothing at first, then that the server is being reached, and only after
/// a while that it is lost. Time in the background does not count: the connection is closed there
/// on purpose, and the clock starts again when the app is back in front.
@MainActor
final class NativeHomeConnectionMonitor: ObservableObject {
    /// How the connection is doing, as the pages should show it.
    enum Phase: Equatable {
        /// Open, or away for so little that nothing is said.
        case ready
        /// Away, and being reached.
        case waiting
        /// Away for long enough to say so.
        case lost
    }

    @Published private(set) var phase: Phase = .waiting
    /// Sends each time the connection opens, however short it was away: what changed meanwhile was
    /// missed even when nothing was said of the drop.
    let opened = PassthroughSubject<Void, Never>()

    /// How long a connection that was open may be away before the pages say it is being reached.
    private let waitingDelay: Duration
    /// How much longer before they say it is lost.
    private let lostDelay: Duration
    private let notificationCenter: NotificationCenter
    private var isReady = false
    private var isInBackground = false
    private var clock: Task<Void, Never>?
    private var observers: [NSObjectProtocol] = []
    private weak var connection: HAConnection?

    init(
        waitingDelay: Duration = .seconds(1),
        lostDelay: Duration = .seconds(5),
        notificationCenter: NotificationCenter = .default
    ) {
        self.waitingDelay = waitingDelay
        self.lostDelay = lostDelay
        self.notificationCenter = notificationCenter
    }

    deinit {
        clock?.cancel()
        observers.forEach(notificationCenter.removeObserver)
    }

    /// Starts counting, before there is a connection to follow: right after launch the server's
    /// address is not known yet, and that wait is time away like any other.
    func begin() {
        guard observers.isEmpty else { return }
        observers = [
            notificationCenter.addObserver(
                forName: UIApplication.didEnterBackgroundNotification,
                object: nil,
                queue: .main
            ) { [weak self] _ in
                MainActor.assumeIsolated { self?.didEnterBackground() }
            },
            notificationCenter.addObserver(
                forName: UIApplication.willEnterForegroundNotification,
                object: nil,
                queue: .main
            ) { [weak self] _ in
                MainActor.assumeIsolated { self?.willEnterForeground() }
            },
        ]
        phase = .waiting
        startClock()
    }

    /// Follows a connection from now on.
    func follow(_ connection: HAConnection) {
        self.connection = connection
        observers.append(notificationCenter.addObserver(
            forName: HAConnectionState.didTransitionToStateNotification,
            object: connection,
            queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated { self?.connectionDidChange() }
        })
        connectionDidChange()
    }

    /// Stops following: nothing is said about a server the pages are not drawn from.
    func stop() {
        clock?.cancel()
        clock = nil
        observers.forEach(notificationCenter.removeObserver)
        observers = []
        connection = nil
        isReady = false
    }

    /// The connection opened or closed.
    func update(isReady: Bool) {
        guard isReady != self.isReady else { return }
        self.isReady = isReady
        clock?.cancel()
        clock = nil
        if isReady {
            phase = .ready
            opened.send()
        } else if !isInBackground {
            startClock()
        }
    }

    func didEnterBackground() {
        isInBackground = true
        // Whatever was said stays said; nothing more is while nobody is looking.
        clock?.cancel()
        clock = nil
    }

    func willEnterForeground() {
        isInBackground = false
        if !isReady {
            startClock()
        }
    }

    private func connectionDidChange() {
        guard let connection else { return }
        if case .ready = connection.state {
            update(isReady: true)
        } else {
            update(isReady: false)
        }
    }

    /// Counts the time away from here: being reached after a moment, lost after a while.
    private func startClock() {
        clock?.cancel()
        clock = Task { [weak self, waitingDelay, lostDelay] in
            if self?.phase == .ready {
                try? await Task.sleep(for: waitingDelay)
                guard !Task.isCancelled else { return }
                self?.phase = .waiting
            }
            guard self?.phase == .waiting else { return }
            try? await Task.sleep(for: lostDelay)
            guard !Task.isCancelled else { return }
            self?.phase = .lost
        }
    }
}
