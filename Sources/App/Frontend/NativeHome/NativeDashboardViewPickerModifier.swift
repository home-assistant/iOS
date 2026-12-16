import SFSafeSymbols
import Shared
import SwiftUI

/// Gives a dashboard's root screen its title and the way to go between its views, in the place
/// the Native Home configuration chooses: the title's menu, or a segmented control in a bar at
/// the top or the bottom of the screen.
struct NativeDashboardViewPickerModifier: ViewModifier {
    @ObservedObject private var configuration = NativeHomeConfiguration.shared

    /// The views to go between. Fewer than two, and there is nothing to pick.
    let views: [LovelaceView]
    let selection: String
    let onSelect: (String) -> Void

    func body(content: Content) -> some View {
        if views.count < 2 {
            content.nativeHomeBarStyle()
        } else {
            switch configuration.viewPickerStyle {
            case .titleMenu:
                // A title that is a menu is the bar's small one: a large title is plain text.
                content
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbarTitleMenu {
                        ForEach(views) { view in
                            Button {
                                onSelect(view.id)
                            } label: {
                                if view.id == selection {
                                    Label(view.title ?? view.id, systemSymbol: .checkmark)
                                } else {
                                    Text(view.title ?? view.id)
                                }
                            }
                        }
                    }
            case .topSegmented:
                content
                    .nativeHomeBarStyle()
                    .modifier(Bar(edge: .top, views: views, selection: selection, onSelect: onSelect))
            case .bottomSegmented:
                content
                    .nativeHomeBarStyle()
                    .modifier(Bar(edge: .bottom, views: views, selection: selection, onSelect: onSelect))
            }
        }
    }

    /// The segmented control as a bar of the screen, which the content scrolls under the way it
    /// does under the system's bars.
    private struct Bar: ViewModifier {
        let edge: VerticalEdge
        let views: [LovelaceView]
        let selection: String
        let onSelect: (String) -> Void

        func body(content: Content) -> some View {
            if #available(iOS 26.0, *) {
                content.safeAreaBar(edge: edge, spacing: .zero) {
                    NativeDashboardViewPicker(views: views, selection: selection, onSelect: onSelect)
                }
            } else {
                content.safeAreaInset(edge: edge, spacing: .zero) {
                    NativeDashboardViewPicker(views: views, selection: selection, onSelect: onSelect)
                        .background(.bar)
                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        Color.clear
            .navigationTitle("Home")
            .modifier(NativeDashboardViewPickerModifier(
                views: [DashboardPreviewFixtures.overview, DashboardPreviewFixtures.view(atPath: "areas-living_room")],
                selection: DashboardPreviewFixtures.overview.id,
                onSelect: { _ in }
            ))
    }
}
