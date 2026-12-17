import SwiftUI

/// What a view shows above its sections: a card, and the view's badges. The app's side of the
/// frontend's `hui-view-header`.
///
/// It draws nothing for a view with neither.
struct DashboardViewHeaderView: View {
    @EnvironmentObject private var context: DashboardContext

    let view: HADashboardView

    var body: some View {
        let card = view.header?.card
        let badges = view.badges.filter { badge in
            if case .unknown = badge.content {
                return false
            }
            return true
        }
        let layout = view.header?.layout ?? .center
        // `.layout { align-items: flex-start }`, `.layout.center { align-items: center }`: only the
        // centred layout is centred. The responsive one starts at the leading edge like `start`
        // on a phone; on a wide screen the frontend puts the badges beside the card, which is not
        // drawn here yet.
        let alignment: HorizontalAlignment = layout == .center ? .center : .leading
        let badgesFirst = view.header?.badgesPosition == .top

        if card != nil || !badges.isEmpty {
            VStack(alignment: alignment, spacing: DesignSystem.Spaces.two) {
                if let card, !badgesFirst {
                    DashboardCardView(card: card)
                        .multilineTextAlignment(alignment == .center ? .center : .leading)
                        .dashboardTapSource(id: "header")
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
                            // The row runs past the view's margins and whatever bar the phone
                            // keeps at its side, edge to edge, while it scrolls. Its frame stays
                            // inside them, so it starts and ends clear of both.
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
                        .dashboardTapSource(id: "header")
                }
            }
            .frame(maxWidth: .infinity, alignment: Alignment(horizontal: alignment, vertical: .center))
        }
    }
}

private extension DashboardViewHeaderView {
    /// Lets a scrolling row of badges show past its own frame, to the edges of the screen.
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
