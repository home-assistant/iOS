import HADashboardRuntimeKit
import HADashboardUIKit
import SwiftUI

/// The view that is open in the dashboard editor, laid out as the dashboard lays it out.
struct DashboardEditorViewContent: View {
    @EnvironmentObject private var model: DashboardEditorModel
    @EnvironmentObject private var context: DashboardContext

    let viewIndex: Int

    var body: some View {
        if model.document.views.indices.contains(viewIndex) {
            let value = model.document.views[viewIndex]
            let view = HADashboardParser.view(from: value)
            GeometryReader { proxy in
                // Without a bar, as the view is outside the editor.
                ScrollView(showsIndicators: false) {
                    layout(value, view: view, width: proxy.size.width)
                        .haPageBackgroundContent()
                }
            }
            .haThemedText()
            .dashboardPageBackground(view.background, context: context)
            .dashboardTheme(view.theme)
        } else {
            HAAlertView(model.strings.noViews)
                .padding(DesignSystem.Spaces.two)
                .frame(maxHeight: .infinity, alignment: .top)
                .dashboardPageBackground(context: context)
        }
    }

    /// Each layout is erased: they are large, and one type made of all of them is larger still.
    private func layout(_ value: HADashboardValue, view: HADashboardView, width: CGFloat) -> AnyView {
        guard value["strategy"] == nil else {
            return AnyView(HAAlertView(model.strings.strategyViewNote).padding(DesignSystem.Spaces.two))
        }
        switch HADashboardViewType(value: value) {
        case .sections:
            return AnyView(DashboardEditorSections(viewIndex: viewIndex, view: view, width: width))
        case let type:
            let place = DashboardEditPlace(viewType: type)
            return AnyView(DashboardEditorCards(viewIndex: viewIndex, place: place, width: width))
        }
    }
}

#Preview {
    DashboardEditorViewContent(viewIndex: 0)
        .dashboardEditorPreview()
}
