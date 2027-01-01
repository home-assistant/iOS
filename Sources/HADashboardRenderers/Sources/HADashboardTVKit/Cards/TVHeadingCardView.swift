#if os(tvOS)
import SwiftUI

/// The title of a section, with what its badges say beside it. One that leads somewhere is a stop
/// for the remote.
struct TVHeadingCardView: View {
    @EnvironmentObject private var context: DashboardContext

    let card: HADashboardHeadingCard

    var body: some View {
        HStack(spacing: 24) {
            if card.tapAction?.isActionable == true {
                Button {
                    context.run(card.tapAction, from: .heading)
                } label: {
                    title
                        .padding(.horizontal, 20)
                        .padding(.vertical, 8)
                }
                .buttonStyle(TVCardButtonStyle(fill: .clear, cornerRadius: 16))
                // The title stays in line with the cards under it.
                .padding(.leading, -20)
            } else {
                title
            }
            ForEach(card.badges) { badge in
                if case let .entity(entity) = badge.content {
                    TVHeadingBadgeView(badge: entity, entity: context.states.observable(for: entity.entity))
                }
            }
            Spacer(minLength: 0)
        }
        .onPage()
    }

    private var title: some View {
        HStack(spacing: 14) {
            if let icon = card.icon {
                TVCardIcon(
                    icon: MaterialDesignIcons(serversideValueNamed: icon, fallback: .helpCircleOutlineIcon),
                    size: isSubtitle ? 30 : 38
                )
            }
            TVCardText(text: card.heading ?? "", isSecondary: isSubtitle)
                .font(.system(size: isSubtitle ? 31 : 38, weight: .semibold))
        }
    }

    private var isSubtitle: Bool {
        card.style == .subtitle
    }
}

#Preview {
    TVHeadingCardView(card: HADashboardHeadingCard(value: ["heading": "Living room", "icon": "mdi:sofa"]))
        .padding(80)
        .environmentObject(TVDashboardPreviewFixtures.context)
}
#endif
