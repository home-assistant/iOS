import SwiftUI

/// One row of an entities card, whatever kind it is: the app's side of the frontend's
/// `hui-*-row` elements.
///
/// The parser hands over every row there is. What each becomes here is this renderer's choice:
/// most are drawn, and the ones with no native version yet say so in place.
struct DashboardRowView: View {
    @EnvironmentObject private var context: DashboardContext

    let row: HADashboardRow
    /// Whether the row starts its card, where a section has nothing to be divided from.
    var isFirst = false

    var body: some View {
        switch row.content {
        case let .entity(entity):
            DashboardEntityRowView(row: entity, entity: context.states.observable(for: entity.entity))
        case .divider:
            Divider()
        case let .section(label):
            HAEntitiesSectionRow(label: label, isFirst: isFirst)
        case let .text(text):
            HAEntityRow(
                name: text.name ?? "",
                icon: Self.icon(text.icon),
                color: FrontendColors.stateIconColor.color
            ) {
                Text(text.text)
            }
        case let .weblink(link):
            HAEntityRow(
                name: link.name ?? link.url,
                icon: Self.icon(link.icon) ?? .openInNewIcon,
                color: FrontendColors.stateIconColor.color,
                onTap: { context.perform(.openURL(link.url)) }
            ) {
                EmptyView()
            }
        case let .button(button):
            HAEntityRow(
                name: button.name ?? button.entity.map { context.presenter.name(entityId: $0, entity: nil) } ?? "",
                icon: Self.icon(button.icon),
                color: FrontendColors.stateIconColor.color
            ) {
                Button(button.actionName ?? context.strings.run) {
                    // With nothing configured, the frontend opens the details of the row's entity.
                    context.run(
                        button.tapAction,
                        entityId: button.entity,
                        fallback: button.entity == nil ? .none : .moreInfo(entityId: nil),
                        doubleTap: button.doubleTapAction
                    )
                }
                .buttonStyle(.haCompact(.brand, appearance: .plain, size: .small))
                // As in the frontend, it is the button that is held, not its row.
                .haHoldAction(context.hold(button.holdAction, entityId: button.entity), isOverButton: true)
            }
        case let .performAction(action):
            HAEntityRow(
                name: action.name ?? "",
                icon: Self.icon(action.icon) ?? .roomServiceIcon,
                color: FrontendColors.stateIconColor.color
            ) {
                Button(action.actionName ?? context.strings.run) {
                    context.perform(.performAction(action.call))
                }
                .buttonStyle(.haCompact(.brand, appearance: .plain, size: .small))
            }
        case let .attribute(attribute):
            DashboardAttributeRowView(row: attribute, entity: context.states.observable(for: attribute.entity))
        case let .conditional(conditional):
            DashboardConditional(conditions: conditional.conditions, states: context.states) {
                DashboardRowView(row: conditional.row)
            }
        case .buttons, .cast, .unknown:
            // Said, rather than left out: the row is in the dashboard and has no native version.
            HAEntityRow(
                name: context.strings.rowNotAvailable,
                icon: .alertCircleOutlineIcon,
                color: FrontendColors.stateIconColor.color,
                secondary: row.type
            ) {
                EmptyView()
            }
        }
    }

    private static func icon(_ name: String?) -> MaterialDesignIcons? {
        name.map { MaterialDesignIcons(serversideValueNamed: $0, fallback: .dotsHorizontalIcon) }
    }
}

#Preview {
    VStack(spacing: DesignSystem.Spaces.one) {
        ForEach(HADashboardEntitiesCard(value: [
            "entities": [
                "light.ceiling",
                ["type": "section", "label": "More"],
                ["type": "text", "name": "Note", "text": "Hello"],
                ["type": "weblink", "name": "Home Assistant", "url": "https://www.home-assistant.io"],
                ["type": "button", "name": "Restart", "action_name": "Run"],
                ["type": "cast"],
            ],
        ]).rows) { row in
            DashboardRowView(row: row)
        }
    }
    .padding()
    .environmentObject(DashboardPreviewFixtures.context)
}
