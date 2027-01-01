import SwiftUI

/// Where the cards of a view are drawn, for a drag to find the one under the finger.
struct DashboardCardFramesKey: PreferenceKey {
    static let defaultValue: [DashboardReorderableCard.ID: CGRect] = [:]

    static func reduce(value: inout [String: CGRect], nextValue: () -> [String: CGRect]) {
        value.merge(nextValue()) { _, last in last }
    }
}
