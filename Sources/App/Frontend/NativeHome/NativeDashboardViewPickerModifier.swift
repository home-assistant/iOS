import SFSafeSymbols
import Shared
import SwiftUI

/// Gives a dashboard's root screen its title and the way to go between its views, in the place
/// the Native Home configuration chooses.
struct NativeDashboardViewPickerModifier: ViewModifier {
    @ObservedObject private var configuration = NativeHomeConfiguration.shared

    /// The name of the view on screen.
    let title: String
    /// The views to go between. Fewer than two, and there is nothing to pick.
    let views: [DashboardViewChoice]
    let selection: String
    let onSelect: (String) -> Void

    func body(content: Content) -> some View {
        if views.count < 2 {
            content.dashboardBarStyle()
        } else {
            switch configuration.viewPickerStyle {
            case .titleMenu:
                content
                    .modifier(TitleMenu(title: title, views: views, selection: selection, onSelect: onSelect))
            case .topSegmented:
                content
                    .dashboardBarStyle()
                    .modifier(TopBar(views: views, selection: selection, onSelect: onSelect))
            case .bottomSegmented:
                // A bar of the screen over the content's foot, which follows the tab bar down into
                // the room it leaves when it shrinks on scroll.
                content
                    .dashboardBarStyle()
                    .modifier(BottomBar {
                        NativeDashboardViewPill(views: views, selection: selection, onSelect: onSelect)
                    })
            case .bottomMenu:
                content
                    .dashboardBarStyle()
                    .modifier(BottomBar {
                        NativeDashboardViewMenu(
                            title: title,
                            views: views,
                            selection: selection,
                            onSelect: onSelect,
                            indicator: .chevronUpChevronDown
                        )
                        .padding(.horizontal, DesignSystem.Spaces.two)
                        .frame(minHeight: 48)
                        .modifier(NativeHomeGlassPill())
                        .padding(.bottom, DesignSystem.Spaces.one)
                    })
            }
        }
    }

    /// The title as the menu: a capsule of its own at the leading end of the bar, with the view's
    /// icon, in place of the bar's own title (which is text alone).
    private struct TitleMenu: ViewModifier {
        let title: String
        let views: [DashboardViewChoice]
        let selection: String
        let onSelect: (String) -> Void

        func body(content: Content) -> some View {
            if #available(iOS 18.0, *) {
                content
                    .navigationBarTitleDisplayMode(.inline)
                    .modify { view in
                        // The bar's soft edges, which the title's own style would have given.
                        if #available(iOS 26.0, *) {
                            view.scrollEdgeEffectStyle(.soft, for: [.top, .bottom])
                        } else {
                            view
                        }
                    }
                    .toolbar(removing: .title)
                    .toolbar {
                        NativeDashboardViewMenuItem(
                            title: title,
                            views: views,
                            selection: selection,
                            onSelect: onSelect
                        )
                    }
            } else {
                // The bar's title cannot be taken out here: the menu stands where it is drawn.
                content
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        NativeDashboardViewMenuItem(
                            title: title,
                            views: views,
                            selection: selection,
                            onSelect: onSelect,
                            placement: .principal
                        )
                    }
            }
        }
    }

    /// Controls at the foot of the screen as a bar of it (`safeAreaBar`): the content scrolls under
    /// them with the system's soft edge, and they sit on the safe area's edge, which moves down as
    /// the tab bar shrinks on scroll.
    private struct BottomBar<Bar: View>: ViewModifier {
        @ViewBuilder let bar: () -> Bar

        func body(content: Content) -> some View {
            if #available(iOS 26.0, *) {
                content.safeAreaBar(edge: .bottom, spacing: .zero, content: bar)
            } else {
                content.safeAreaInset(edge: .bottom, spacing: .zero, content: bar)
            }
        }
    }

    /// The segmented control as a bar of the screen, which the content scrolls under the way it
    /// does under the system's bars.
    private struct TopBar: ViewModifier {
        let views: [DashboardViewChoice]
        let selection: String
        let onSelect: (String) -> Void

        func body(content: Content) -> some View {
            if #available(iOS 26.0, *) {
                content.safeAreaBar(edge: .top, spacing: .zero) {
                    NativeDashboardViewPicker(views: views, selection: selection, onSelect: onSelect)
                }
            } else {
                content.safeAreaInset(edge: .top, spacing: .zero) {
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
                title: "Home",
                views: [
                    DashboardViewChoice(DashboardPreviewFixtures.overview),
                    DashboardViewChoice(DashboardPreviewFixtures.view(atPath: "areas-living_room")),
                ],
                selection: DashboardPreviewFixtures.overview.id,
                onSelect: { _ in }
            ))
    }
}
