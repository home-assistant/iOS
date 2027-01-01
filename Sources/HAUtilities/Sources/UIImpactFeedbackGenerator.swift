#if os(macOS)
import Foundation

/// UIKit's name, for code that plays a haptic on iOS. A Mac has none to feel, so it does nothing.
public final class UIImpactFeedbackGenerator {
    public enum FeedbackStyle: Int {
        case light, medium, heavy, soft, rigid
    }

    public init(style: FeedbackStyle = .medium) {}
    public func prepare() {}
    public func impactOccurred() {}
}
#endif
