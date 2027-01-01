import HADashboardRuntimeKit
import HADashboardUIKit
import SwiftUI

extension View {
    /// Gives a part of the dashboard editor the fixture dashboard, for its preview.
    @MainActor
    func dashboardEditorPreview(_ model: DashboardEditorModel? = nil) -> some View {
        let model = model ?? DashboardEditorDemoFixtures.model()
        return environmentObject(model)
            .environmentObject(DashboardPanelsPreviewFixtures.context)
            .task {
                await model.session.load()
            }
    }
}
