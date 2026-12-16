import Shared
import SwiftUI

/// The views of a dashboard, to go between them: the frontend's row of tabs, as a segmented
/// control under the bar (icons where every view has one, names otherwise) and a menu for more
/// views than fit one. The screen's title stays a title.
struct NativeDashboardViewPicker: View {
    let views: [LovelaceView]
    let selection: String
    let onSelect: (String) -> Void

    /// The most views a segmented control has room for across a phone when they are named.
    private static let titleLimit = 4
    /// The most it has room for when each is an icon, as the frontend's tabs are for a view that
    /// has one.
    private static let iconLimit = 8
    private static let iconSize = CGSize(width: 20, height: 20)

    var body: some View {
        let binding = Binding(
            get: { selection },
            set: { viewId in
                if viewId != selection {
                    onSelect(viewId)
                }
            }
        )
        let allHaveIcons = views.allSatisfy { $0.icon?.isEmpty == false }
        Group {
            if views.count <= (allHaveIcons ? Self.iconLimit : Self.titleLimit) {
                Picker(L10n.NativeHome.views, selection: binding) {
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
            } else {
                Picker(L10n.NativeHome.views, selection: binding) {
                    ForEach(views) { view in
                        Text(view.title ?? view.id).tag(view.id)
                    }
                }
                .pickerStyle(.menu)
                .tint(.primary)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .padding(.horizontal, DesignSystem.Spaces.two)
        .padding(.bottom, DesignSystem.Spaces.one)
    }
}

#Preview {
    NativeDashboardViewPicker(
        views: [DashboardPreviewFixtures.overview],
        selection: DashboardPreviewFixtures.overview.id,
        onSelect: { _ in }
    )
}
