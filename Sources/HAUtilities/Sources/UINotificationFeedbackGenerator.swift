#if os(macOS)
import Foundation

/// UIKit's name, for code that plays a haptic on iOS. A Mac has none to feel, so it does nothing.
public final class UINotificationFeedbackGenerator {
    public enum FeedbackType: Int {
        case success, warning, error
    }

    public init() {}
    public func prepare() {}
    public func notificationOccurred(_ type: FeedbackType) {}
}
#endif
