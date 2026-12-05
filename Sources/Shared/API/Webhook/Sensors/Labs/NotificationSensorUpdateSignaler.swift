import Foundation

/// Signals an update whenever one of a set of notifications is posted, for the sensors whose source
/// announces its changes through `NotificationCenter`.
class NotificationSensorUpdateSignaler: BaseSensorUpdateSignaler {
    let signal: () -> Void
    private let notificationNames: [Notification.Name]
    private var tokens: [NSObjectProtocol] = []
    /// Where the notifications are observed. Replaceable in tests, so the notifications they post don't
    /// reach the signalers of the rest of the process.
    var notificationCenter: NotificationCenter = .default

    init(signal: @escaping () -> Void, relatedSensorsIds: [WebhookSensorId], notificationNames: [Notification.Name]) {
        self.signal = signal
        self.notificationNames = notificationNames
        super.init(relatedSensorsIds: relatedSensorsIds)
    }

    deinit {
        tokens.forEach(notificationCenter.removeObserver)
    }

    /// The only sender to listen to for a notification, or `nil` for any. A source the app owns names
    /// its own instance, so another instance of it (one made in a test, say) doesn't signal.
    func sender(of name: Notification.Name) -> AnyObject? {
        nil
    }

    /// Runs before the notifications are observed, for a source that only posts once told to.
    func willStartObserving() {}

    /// Runs once the notifications are observed, for a source to start posting without one being missed.
    func didStartObserving() {}

    /// Runs once the notifications are no longer observed.
    func didStopObserving() {}

    override func observe() {
        super.observe()
        guard !isObserving else { return }
        willStartObserving()
        for name in notificationNames {
            let token = notificationCenter
                .addObserver(forName: name, object: sender(of: name), queue: nil) { [weak self] _ in
                    self?.signal()
                }
            tokens.append(token)
        }
        isObserving = true
        didStartObserving()

        #if DEBUG
        notifyObservation?()
        #endif
    }

    override func stopObserving() {
        super.stopObserving()
        guard isObserving else { return }
        tokens.forEach(notificationCenter.removeObserver)
        tokens.removeAll()
        didStopObserving()
        isObserving = false
    }
}
