import Shared
import SwiftUI

/// Lets the Digital Crown move a screen's value, one step at a click.
struct WatchEntityCrown: ViewModifier {
    let level: WatchEntityLevel?
    @Binding var value: Double

    func body(content: Content) -> some View {
        if let level {
            content
                .focusable()
                .digitalCrownRotation(
                    $value,
                    from: level.range.lowerBound,
                    through: level.range.upperBound,
                    by: level.step,
                    sensitivity: .medium,
                    isContinuous: false,
                    isHapticFeedbackEnabled: true
                )
        } else {
            content
        }
    }
}
