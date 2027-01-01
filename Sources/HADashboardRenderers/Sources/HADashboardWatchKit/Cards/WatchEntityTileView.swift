#if os(watchOS)
import HADashboardKit
import HAIconicKit
import SwiftUI

/// A tile about one entity: its icon in the colour of its state, its name, and what it is doing.
struct WatchEntityTileView: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.dashboardTheme) private var theme
    @Environment(\.watchDashboardNavigation) private var navigation
    @ObservedObject private var entity: DashboardEntityObservable
    private let tile: WatchEntityTile

    init(_ tile: WatchEntityTile, entity: DashboardEntityObservable) {
        self.tile = tile
        self.entity = entity
    }

    var body: some View {
        let presenter = context.presenter
        let state = entity.entity
        let domain = DashboardEntityState.domain(of: tile.entity)
        let tapAction = tile.tapAction ?? .moreInfo(entityId: nil)
        WatchTile(
            icon: presenter.icon(entityId: tile.entity, entity: state, override: tile.icon),
            color: theme.color(presenter.themedColor(entity: state, override: tile.color)),
            primary: presenter.text(tile.name, defaultParts: [], entityId: tile.entity, entity: state)
                ?? presenter.name(entityId: tile.entity, entity: state),
            secondary: presenter.text(
                tile.state,
                defaultParts: DashboardEntityPresenter.defaultStateParts(forDomain: domain),
                entityId: tile.entity,
                entity: state
            ),
            staleLabel: entity.isStale ? context.strings.staleState : nil,
            onIconTap: tile.iconAction(domain: Domain(rawValue: domain)).map { action in
                { context.run(action, entityId: tile.entity) }
            },
            onTap: navigation.isAvailable(tapAction) ? { context.run(tapAction, entityId: tile.entity) } : nil
        )
        .watchHoldPrompt(entityId: tile.entity)
        .updatesEntities([tile.entity])
    }
}

#Preview {
    WatchEntityTileView(
        WatchEntityTile(entity: "light.ceiling"),
        entity: WatchDashboardPreviewFixtures.context.states.observable(for: "light.ceiling")
    )
    .environmentObject(WatchDashboardPreviewFixtures.context)
}
#endif
