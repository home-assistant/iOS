#if os(macOS)
import Foundation

/// UIKit's name, for code that plays a haptic on iOS. A Mac has none to feel, so it does nothing.
public final class UISelectionFeedbackGenerator {
    public init() {}
    public func prepare() {}
    public func selectionChanged() {}
}
#endif
