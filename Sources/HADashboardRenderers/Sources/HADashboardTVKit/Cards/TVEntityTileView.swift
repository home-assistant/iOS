#if os(tvOS)
import HAKit
import SwiftUI

/// A tile about one entity: its icon in the colour of its state, its name, and what it is doing.
/// Selecting it does what a tap on its icon does in the browser, and holding Select opens the details.
struct TVEntityTileView: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.dashboardTheme) private var theme
    @Environment(\.tvTileWasHeld) private var wasHeld
    @ObservedObject private var entity: DashboardEntityObservable
    @State private var picture: UIImage?

    private let tile: TVEntityTile

    init(_ tile: TVEntityTile, entity: DashboardEntityObservable) {
        self.tile = tile
        self.entity = entity
    }

    var body: some View {
        let presenter = context.presenter
        let state = entity.entity
        let domain = DashboardEntityState.domain(of: tile.entity)
        let action = tile.selectAction(domain: Domain(rawValue: domain))
        TVTile(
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
            picture: picture,
            hold: (context.strings.details, {
                wasHeld()
                context.run(.moreInfo(entityId: tile.entity))
            }),
            action: {
                context.run(action, entityId: tile.entity)
            }
        )
        .focusedValue(\.tvTileActsWhenSelected, action.opensDetails ? nil : true)
        .serverPicture(pictureSource, into: $picture)
    }

    private var pictureSource: DashboardImageSource? {
        guard tile.showsPicture, let attributes = entity.entity?.attributes.dictionary,
              let path = attributes["entity_picture_local"] as? String ?? attributes["entity_picture"] as? String,
              !path.isEmpty else {
            return nil
        }
        return .serverPath(path)
    }
}

#Preview {
    TVEntityTileView(
        TVEntityTile(entity: "light.ceiling"),
        entity: TVDashboardPreviewFixtures.context.states.observable(for: "light.ceiling")
    )
    .padding(80)
    .environmentObject(TVDashboardPreviewFixtures.context)
}
#endif
