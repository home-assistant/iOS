import SwiftUI

/// How high the cards of a view that can be reordered are together.
struct DashboardCardAreaHeightKey: PreferenceKey {
    static let defaultValue: CGFloat = 0

    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = max(value, nextValue())
    }
}
