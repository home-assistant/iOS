#if os(iOS) && !targetEnvironment(macCatalyst)
import CallKit
import Foundation

/// Keeps a `CXCallObserver` alive, which is what makes iOS report the calls on the device.
public final class PhoneCallObserver: NSObject, CXCallObserverDelegate {
    /// Posted whenever a call starts, changes or ends.
    public static let didChangeNotification = Notification.Name("HAPhoneCallObserverDidChange")

    private let observer = CXCallObserver()

    override public init() {
        super.init()
        observer.setDelegate(self, queue: nil)
    }

    public var calls: [PhoneCallState] {
        Self.states(of: observer.calls)
    }

    /// Internal for the tests.
    static func states(of calls: [CXCall]) -> [PhoneCallState] {
        calls.map {
            PhoneCallState(
                hasEnded: $0.hasEnded,
                hasConnected: $0.hasConnected,
                isOutgoing: $0.isOutgoing,
                isOnHold: $0.isOnHold
            )
        }
    }

    public func callObserver(_ callObserver: CXCallObserver, callChanged call: CXCall) {
        NotificationCenter.default.post(name: Self.didChangeNotification, object: self)
    }
}
#endif
