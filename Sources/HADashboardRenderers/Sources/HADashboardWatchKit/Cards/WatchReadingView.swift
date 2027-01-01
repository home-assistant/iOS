#if os(watchOS)
import HADashboardKit
import SwiftUI

/// What an entity says, in as little room as it takes: a badge of a view or of a heading.
struct WatchReadingView: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.dashboardTheme) private var theme
    @ObservedObject private var entity: DashboardEntityObservable
    private let entityId: String
    private let content: HADashboardEntityContent?
    /// The icon the configuration names, if any. `nil` for a reading without an icon.
    private let icon: String??

    init(entityId: String, content: HADashboardEntityContent?, icon: String??, entity: DashboardEntityObservable) {
        self.entityId = entityId
        self.content = content
        self.icon = icon
        self.entity = entity
    }

    var body: some View {
        if let state = entity.entity {
            let presenter = context.presenter
            HStack(spacing: 3) {
                if let icon {
                    MaterialIcon(icon: presenter.icon(entityId: entityId, entity: state, override: icon), size: 14)
                        .foregroundStyle(theme.color(presenter.themedColor(entity: state)))
                }
                if let text = presenter.text(
                    content,
                    defaultParts: [.state(variant: nil)],
                    entityId: entityId,
                    entity: state
                ) {
                    Text(text)
                        .font(.caption2)
                        .foregroundStyle(theme.color(.secondaryText))
                        .lineLimit(1)
                }
                if entity.isStale {
                    WatchStaleBadge(label: context.strings.staleState, size: 10)
                }
            }
            .accessibilityElement(children: .combine)
            .accessibilityLabel(presenter.name(entityId: entityId, entity: state))
            .accessibilityValue(
                [presenter.stateText(state), entity.isStale ? context.strings.staleState : nil]
                    .compactMap { $0 }.joined(separator: ", ")
            )
            .updatesEntities([entityId])
        }
    }
}

#Preview {
    WatchReadingView(
        entityId: "sensor.temperature",
        content: nil,
        icon: .some(nil),
        entity: WatchDashboardPreviewFixtures.context.states.observable(for: "sensor.temperature")
    )
    .environmentObject(WatchDashboardPreviewFixtures.context)
}
#endif
