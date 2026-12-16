import Shared
import SwiftUI

/// What a view shows above its sections: a card, and the view's badges. The app's side of the
/// frontend's `hui-view-header`.
///
/// It draws nothing for a view with neither.
struct DashboardViewHeaderView: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.dashboardViewColumns) private var viewColumns

    let view: LovelaceView

    var body: some View {
        let card = view.header?.card
        let badges = view.badges.filter { badge in
            if case .unsupported = badge.content {
                return false
            }
            return true
        }
        let layout = view.header?.layout ?? .center
        // The responsive layout is centered on a phone and spread out on a wide screen.
        let isSpread = layout == .responsive && (viewColumns ?? 1) > 1
        let alignment: HorizontalAlignment = layout == .start || isSpread ? .leading : .center
        let badgesFirst = view.header?.badgesPosition == .top

        if card != nil || !badges.isEmpty {
            VStack(alignment: alignment, spacing: DesignSystem.Spaces.two) {
                if let card, !badgesFirst {
                    DashboardCardView(card: card)
                        .multilineTextAlignment(alignment == .center ? .center : .leading)
                }
                if !badges.isEmpty {
                    if view.header?.badgesWrap == .scroll {
                        // One row that scrolls sideways when it is longer than the screen, and
                        // sits where the header's layout puts it when it is not.
                        ViewThatFits(in: .horizontal) {
                            HStack(spacing: DesignSystem.Spaces.one) {
                                ForEach(badges) { badge in
                                    DashboardBadgeView(badge: badge)
                                }
                            }
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: DesignSystem.Spaces.one) {
                                    ForEach(badges) { badge in
                                        DashboardBadgeView(badge: badge)
                                    }
                                }
                            }
                            .modifier(Unclipped())
                        }
                    } else {
                        // As many rows as the badges need. A badge is never squeezed: its words
                        // stay on one line.
                        FlowLayout(spacing: DesignSystem.Spaces.one, centersRows: alignment == .center) {
                            ForEach(badges) { badge in
                                DashboardBadgeView(badge: badge)
                            }
                        }
                    }
                }
                if let card, badgesFirst {
                    DashboardCardView(card: card)
                        .multilineTextAlignment(alignment == .center ? .center : .leading)
                }
            }
            .frame(maxWidth: .infinity, alignment: Alignment(horizontal: alignment, vertical: .center))
        }
    }
}

private extension DashboardViewHeaderView {
    /// Lets a scrolling row of badges run to the edges of the screen, past the view's margins.
    struct Unclipped: ViewModifier {
        func body(content: Content) -> some View {
            if #available(iOS 17.0, *) {
                content.scrollClipDisabled()
            } else {
                content
            }
        }
    }
}

#Preview {
    VStack(spacing: DesignSystem.Spaces.four) {
        DashboardViewHeaderView(view: DashboardPreviewFixtures.overview)
        DashboardViewHeaderView(view: DashboardPreviewFixtures.view(atPath: "areas-living_room"))
    }
    .padding()
    .environmentObject(DashboardPreviewFixtures.context)
}
