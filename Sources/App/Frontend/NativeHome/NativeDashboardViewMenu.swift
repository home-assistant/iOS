import SFSafeSymbols
import Shared
import SwiftUI

/// The views of a dashboard as a menu opened from the name of the one on screen, each with the
/// icon it was given: the frontend's row of tabs, folded into one control.
struct NativeDashboardViewMenu: View {
    let title: String
    let views: [NativeDashboardViewChoice]
    let selection: String
    let onSelect: (String) -> Void
    /// The symbol that says the name opens a menu.
    var indicator: SFSymbol = .chevronDown

    var body: some View {
        Menu {
            // A picker, for the checkmark the system puts beside the view on screen.
            Picker(L10n.NativeHome.views, selection: Binding(
                get: { selection },
                set: { viewId in
                    if viewId != selection {
                        onSelect(viewId)
                    }
                }
            )) {
                ForEach(views) { view in
                    Label {
                        Text(view.title ?? view.id)
                    } icon: {
                        NativeDashboardViewIcon(view: view)
                    }
                    .tag(view.id)
                }
            }
        } label: {
            HStack(spacing: DesignSystem.Spaces.one) {
                if let current = views.first(where: { $0.id == selection }) {
                    NativeDashboardViewIcon(view: current)
                }
                Text(title)
                    .font(.headline)
                    .lineLimit(1)
                Image(systemSymbol: indicator)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
            }
        }
        .tint(.primary)
        .accessibilityLabel(title)
        .accessibilityHint(L10n.NativeHome.views)
    }
}

#Preview {
    NativeDashboardViewMenu(
        title: "Home",
        views: [NativeDashboardViewChoice(DashboardPreviewFixtures.overview)],
        selection: DashboardPreviewFixtures.overview.id,
        onSelect: { _ in }
    )
}
