#if os(tvOS)
import SwiftUI

/// One entity at the foot of a picture glance card. It acts as a tile does: selecting it is a tap on
/// its icon, and holding Select opens its details.
struct TVPictureGlanceButton: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.dashboardTheme) private var theme
    @ObservedObject private var entity: DashboardEntityObservable

    private let row: HADashboardPictureGlanceEntity
    private let size: CGFloat

    init(row: HADashboardPictureGlanceEntity, size: CGFloat, entity: DashboardEntityObservable) {
        self.row = row
        self.size = size
        self.entity = entity
    }

    var body: some View {
        let presenter = context.presenter
        let state = entity.entity
        let name = presenter.text(row.name, defaultParts: [], entityId: row.entity, entity: state)
            ?? presenter.name(entityId: row.entity, entity: state)
        let caption = [name, state.map(presenter.stateText)].compactMap { $0 }.joined(separator: " · ")
        let tile = TVEntityTile(entity: row.entity, tapAction: row.tapAction)
        TVPictureControl(
            caption: caption,
            accessibilityLabel: caption,
            hold: (context.strings.details, { context.run(.moreInfo(entityId: row.entity)) }),
            action: { context.run(tile.selectAction(domain: tile.domain), entityId: row.entity) },
            label: { isFocused in
                TVPictureIcon(
                    icon: presenter.icon(entityId: row.entity, entity: state, override: row.icon),
                    color: theme.color(presenter.themedColor(entity: state, override: nil)),
                    size: size,
                    isFocused: isFocused
                )
            }
        )
    }
}

#Preview {
    if let row = HADashboardPictureGlanceEntity(value: "light.ceiling") {
        TVPictureGlanceButton(
            row: row,
            size: 68,
            entity: TVDashboardPreviewFixtures.context.states.observable(for: "light.ceiling")
        )
        .padding(120)
        .environmentObject(TVDashboardPreviewFixtures.context)
    }
}
#endif
