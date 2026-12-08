import NetworkExtension

/// An app push manager that reports its provider as running, which a test cannot make the system do.
final class RunningAppPushManager: NEAppPushManager {
    override var isActive: Bool {
        true
    }
}
