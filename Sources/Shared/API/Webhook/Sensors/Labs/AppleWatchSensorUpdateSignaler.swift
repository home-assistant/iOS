#if os(iOS) && !targetEnvironment(macCatalyst)
import Foundation

final class AppleWatchSensorUpdateSignaler: BaseSensorUpdateSignaler, SensorProviderUpdateSignaler {
    private let signal: () -> Void
    private var watchStateToken: HAWatchConnectivity.ObservationToken?
    private var reachabilityToken: HAWatchConnectivity.ObservationToken?

    init(signal: @escaping () -> Void) {
        self.signal = signal
        super.init(relatedSensorsIds: [.appleWatch])
    }

    override func observe() {
        super.observe()
        guard !isObserving else { return }
        let manager = WatchConnectivityManager.shared
        watchStateToken = manager.watchState.observe { [weak self] _ in self?.signal() }
        reachabilityToken = manager.reachability.observe { [weak self] _ in self?.signal() }
        isObserving = true

        #if DEBUG
        notifyObservation?()
        #endif
    }

    override func stopObserving() {
        super.stopObserving()
        guard isObserving else { return }
        let manager = WatchConnectivityManager.shared
        watchStateToken.map(manager.watchState.unobserve)
        reachabilityToken.map(manager.reachability.unobserve)
        watchStateToken = nil
        reachabilityToken = nil
        isObserving = false
    }
}
#endif
