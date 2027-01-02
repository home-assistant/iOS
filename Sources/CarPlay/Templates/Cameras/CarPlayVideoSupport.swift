#if !os(macOS)
import CarPlay

/// Tells whether the connected vehicle can show video, which many can't. The answer doesn't change while
/// connected: a vehicle that supports it but is moving still answers yes.
final class CarPlayVideoSupport: NSObject, CPSessionConfigurationDelegate {
    private lazy var configuration = CPSessionConfiguration(delegate: self)

    var isSupported: Bool {
        guard #available(iOS 26.4, macOS 26.4, *) else { return false }
        return configuration.supportsVideoPlayback
    }
}
#endif
