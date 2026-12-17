import SwiftUI

/// A section heading with its badges: the app's side of the frontend's `hui-heading-card`.
struct DashboardHeadingCardView: View {
    @EnvironmentObject private var context: DashboardContext

    let card: HADashboardHeadingCard

    var body: some View {
        HAHeadingCard(
            heading: card.heading ?? "",
            icon: card.icon.map { MaterialDesignIcons(serversideValueNamed: $0, fallback: .helpCircleOutlineIcon) },
            style: card.style == .subtitle ? .subtitle : .title,
            onTap: card.tapAction?.isActionable == true ? { context.run(card.tapAction, from: .heading) } : nil
        ) {
            ForEach(card.badges) { badge in
                if badge.visibility.isEmpty {
                    DashboardHeadingBadgeView(badge: badge)
                } else {
                    DashboardConditional(conditions: badge.visibility, states: context.states) {
                        DashboardHeadingBadgeView(badge: badge)
                    }
                }
            }
        }
    }
}

#Preview {
    VStack(alignment: .leading) {
        if let card = DashboardPreviewFixtures.card(type: "heading", inViewAtPath: "areas-living_room"),
           case let .heading(heading) = card.content {
            DashboardHeadingCardView(card: heading)
        }
        DashboardHeadingCardView(card: HADashboardHeadingCard(value: [
            "heading": "Kitchen",
            "heading_style": "subtitle",
        ]))
    }
    .padding()
    .environmentObject(DashboardPreviewFixtures.context)
}
