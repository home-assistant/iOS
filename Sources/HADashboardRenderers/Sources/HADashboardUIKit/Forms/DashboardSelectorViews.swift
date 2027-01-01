import SwiftUI

/// The fields a form's host draws itself: a selector whose editor is a page of its own (a card's
/// features, the conditions of its visibility, the action a tap performs) is drawn by who has that
/// editor. `nil` for one the host leaves to ``DashboardSelectorView``.
public struct DashboardSelectorViews {
    public let view: @MainActor (DashboardSelectorRequest) -> AnyView?

    public init(view: @escaping @MainActor (DashboardSelectorRequest) -> AnyView? = { _ in nil }) {
        self.view = view
    }
}
