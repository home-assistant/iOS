#if !os(macOS)
import BackgroundTasks
import Foundation

/// The parts of a `BGTask` a launch handler drives, so the handler can run against a test double:
/// the system creates every `BGTask` itself.
protocol BackgroundRefreshTask: AnyObject {
    var expirationHandler: (() -> Void)? { get set }
    func setTaskCompleted(success: Bool)
}

extension BGTask: BackgroundRefreshTask {}
#endif
