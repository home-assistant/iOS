import HADashboardRuntimeKit
import HADashboardUIKit
import SwiftUI

extension View {
    /// What a page of the card dialog finds around it, for the previews of the pages' parts.
    @MainActor
    func dashboardConfigPreview(
        _ root: HADashboardValue,
        grid: DashboardConfigGridPlace? = nil
    ) -> some View {
        let context = DashboardPanelsPreviewFixtures.context
        return environment(\.dashboardSelectorViews, .dashboardConfig)
            .environmentObject(DashboardConfigEditing(
                root: root,
                grid: grid,
                strings: DashboardEditorStrings(),
                clipboard: DashboardClipboard(),
                services: DashboardConfigServices(host: DashboardPanelsPreviewHost(context: context))
            ))
            .environmentObject(context)
    }
}
