import Foundation

/// Signals an update whenever one of a set of notifications is posted, for the sensors whose source
/// announces its changes through `NotificationCenter`.
class NotificationSensorUpdateSignaler: BaseSensorUpdateSignaler {
    let signal: () -> Void
    private let notificationNames: [Notification.Name]
    private var tokens: [NSObjectProtocol] = []

    init(signal: @escaping () -> Void, relatedSensorsIds: [WebhookSensorId], notificationNames: [Notification.Name]) {
        self.signal = signal
        self.notificationNames = notificationNames
        super.init(relatedSensorsIds: relatedSensorsIds)
    }

    deinit {
        tokens.forEach(NotificationCenter.default.removeObserver)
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
            let token = NotificationCenter.default
                .addObserver(forName: name, object: nil, queue: nil) { [weak self] _ in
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
        tokens.forEach(NotificationCenter.default.removeObserver)
        tokens.removeAll()
        didStopObserving()
        isObserving = false
    }
}
