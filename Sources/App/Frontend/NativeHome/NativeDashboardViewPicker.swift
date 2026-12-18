import Shared
import SwiftUI

/// The views of a dashboard as a segmented control: the frontend's row of tabs, with an icon for a
/// view where every view has one and its name otherwise.
///
/// The segments keep their own width. With more of them than the screen is wide, the control
/// scrolls sideways rather than squeezing its labels.
struct NativeDashboardViewPicker: View {
    let views: [NativeDashboardViewChoice]
    let selection: String
    let onSelect: (String) -> Void

    private static let iconSize = CGSize(width: 20, height: 20)

    var body: some View {
        // Offered its natural width first: a control that fits stretches across the bar, and
        // one that does not scrolls.
        ViewThatFits(in: .horizontal) {
            picker
                .padding(.horizontal, DesignSystem.Spaces.two)
            ScrollView(.horizontal, showsIndicators: false) {
                picker
                    .fixedSize()
                    .padding(.horizontal, DesignSystem.Spaces.two)
            }
        }
        .padding(.vertical, DesignSystem.Spaces.one)
    }

    private var picker: some View {
        let allHaveIcons = views.allSatisfy { $0.icon?.isEmpty == false }
        return Picker(
            L10n.NativeHome.views,
            selection: Binding(
                get: { selection },
                set: { viewId in
                    if viewId != selection {
                        onSelect(viewId)
                    }
                }
            )
        ) {
            ForEach(views) { view in
                if allHaveIcons, let icon = view.icon {
                    Image(
                        uiImage: MaterialDesignIcons(serversideValueNamed: icon, fallback: .viewDashboardIcon)
                            .image(ofSize: Self.iconSize, color: .label)
                    )
                    .renderingMode(.template)
                    .accessibilityLabel(view.title ?? view.id)
                    .tag(view.id)
                } else {
                    Text(view.title ?? view.id).tag(view.id)
                }
            }
        }
        .pickerStyle(.segmented)
    }
}

#Preview {
    NativeDashboardViewPicker(
        views: [NativeDashboardViewChoice(DashboardPreviewFixtures.overview)],
        selection: DashboardPreviewFixtures.overview.id,
        onSelect: { _ in }
    )
}
