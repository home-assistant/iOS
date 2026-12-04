#if os(iOS)
import Foundation
import HAKit
import Network

/// Follows the network path for the sensors that report on it.
///
/// `NWPathMonitor` only evaluates a path once it is started, and does so asynchronously, so the
/// first read starts it and has nothing to give yet; the change it posts moments later is what
/// brings the sensors up to date.
public final class NetworkPathMonitor {
    /// Posted on every path update, from the monitor's own queue.
    public static let didChangeNotification = Notification.Name("HANetworkPathMonitorDidChange")

    private let monitor = NWPathMonitor()
    private let queue = DispatchQueue(label: "network-path-monitor", qos: .utility)
    private let latest = HAProtected<NetworkPathStatus?>(value: nil)
    private let isStarted = HAProtected<Bool>(value: false)

    public init() {}

    deinit {
        monitor.cancel()
    }

    /// The latest path, or `nil` until the monitor has evaluated the first one.
    public var status: NetworkPathStatus? {
        startIfNeeded()
        return latest.read { $0 }
    }

    private func startIfNeeded() {
        let shouldStart = isStarted.mutate { isStarted -> Bool in
            defer { isStarted = true }
            return !isStarted
        }
        guard shouldStart else { return }

        monitor.pathUpdateHandler = { [weak self] path in
            guard let self else { return }
            latest.mutate { $0 = NetworkPathStatus(path: path) }
            NotificationCenter.default.post(name: Self.didChangeNotification, object: self)
        }
        monitor.start(queue: queue)
    }
}
#endif
