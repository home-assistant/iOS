#if os(watchOS)
import HADashboardKit
import HAIconicKit
import SFSafeSymbols
import SwiftUI

/// The title of a section, with what its badges say beside it. One that leads somewhere has a chevron.
struct WatchHeadingCardView: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.dashboardTheme) private var theme
    @Environment(\.watchDashboardNavigation) private var navigation
    let card: HADashboardHeadingCard

    var body: some View {
        HStack(spacing: 6) {
            if navigation.isAvailable(card.tapAction) {
                Button {
                    context.run(card.tapAction, from: .heading)
                } label: {
                    HStack(spacing: 4) {
                        title
                        Image(systemSymbol: .chevronForward)
                            .font(.caption2.weight(.bold))
                            .foregroundStyle(theme.color(.secondaryText))
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            } else {
                title
            }
            Spacer(minLength: 0)
            ForEach(card.badges.prefix(2)) { badge in
                if case let .entity(entity) = badge.content {
                    WatchReadingView(
                        entityId: entity.entity,
                        content: entity.content,
                        icon: entity.showsIcon ? .some(entity.icon) : nil,
                        entity: context.states.observable(for: entity.entity)
                    )
                }
            }
        }
        .padding(.horizontal, 4)
        .accessibilityAddTraits(.isHeader)
    }

    private var title: some View {
        HStack(spacing: 5) {
            if let icon = card.icon {
                MaterialIcon(
                    icon: MaterialDesignIcons(serversideValueNamed: icon, fallback: .helpCircleOutlineIcon),
                    size: 16
                )
            }
            Text(card.heading ?? "")
                .font(.system(card.style == .subtitle ? .footnote : .headline, design: .rounded).weight(.semibold))
                .lineLimit(1)
        }
        .foregroundStyle(theme.color(card.style == .subtitle ? .secondaryText : .primaryText))
    }
}

#Preview {
    WatchHeadingCardView(card: HADashboardHeadingCard(value: [
        "heading": "Living room", "icon": "mdi:sofa", "badges": [["type": "entity", "entity": "sensor.temperature"]],
    ]))
    .environmentObject(WatchDashboardPreviewFixtures.context)
}
#endif
