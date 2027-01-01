import HADashboardUIKit
import SwiftUI

/// The host's "Add integration" page (`dialog-add-integration`), which the settings' pages open and
/// know nothing of. Set through ``SwiftUICore/EnvironmentValues/dashboardAddIntegration``.
public struct DashboardAddIntegrationAction {
    private let page: @MainActor (
        _ start: DashboardAddIntegrationStart,
        _ isPushed: Bool,
        _ onFinish: @escaping (DataEntryFlowStep?) -> Void
    ) -> AnyView

    /// - Parameter page: Makes the page. `isPushed` says whether it is pushed on a stack, whose back
    ///   button then leaves it, rather than the root of a sheet's; `onFinish` is told how a flow it
    ///   ran ended.
    public init(
        page: @escaping @MainActor (
            _ start: DashboardAddIntegrationStart,
            _ isPushed: Bool,
            _ onFinish: @escaping (DataEntryFlowStep?) -> Void
        ) -> AnyView
    ) {
        self.page = page
    }

    @MainActor
    public func callAsFunction(
        _ start: DashboardAddIntegrationStart = .all,
        isPushed: Bool = false,
        onFinish: @escaping (DataEntryFlowStep?) -> Void = { _ in }
    ) -> AnyView {
        page(start, isPushed, onFinish)
    }
}
