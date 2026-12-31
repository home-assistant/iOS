#if os(macOS)
import Foundation

// UIKit's haptic generators, for code that plays a haptic on iOS: a Mac has none to feel, so these do
// nothing.

public final class UIImpactFeedbackGenerator {
    public enum FeedbackStyle: Int {
        case light, medium, heavy, soft, rigid
    }

    public init(style: FeedbackStyle = .medium) {}
    public func prepare() {}
    public func impactOccurred() {}
}

public final class UINotificationFeedbackGenerator {
    public enum FeedbackType: Int {
        case success, warning, error
    }

    public init() {}
    public func prepare() {}
    public func notificationOccurred(_ type: FeedbackType) {}
}
#endif
