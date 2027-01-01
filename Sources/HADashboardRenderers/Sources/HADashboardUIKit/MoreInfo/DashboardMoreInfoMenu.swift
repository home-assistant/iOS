import HAKit
import SFSafeSymbols
import SwiftUI

/// The menu of an entity's details: what the frontend's dialog keeps under the three dots of its
/// header, in the same order. Each entry opens a screen of the details, leads to a page of the
/// server's, or names something that has no native version yet.
///
/// An administrator gets all of it. Anyone else gets what the frontend gives them: adding the
/// entity to something.
struct DashboardMoreInfoMenu: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.dashboardMoreInfoPush) private var push
    @Environment(\.dashboardConfigDestination) private var configDestination

    let entity: HAEntity
    /// Whether the entity saves favourites of its own, which can be reset.
    var canResetFavorites = false
    /// Asks to go back to the favourites the entity comes with.
    var onResetFavorites: () -> Void = {}
    /// Opens a screen of the details.
    let onOpen: (DashboardMoreInfoRoute) -> Void

    /// The domains whose entities have an editor of their own in the server's settings, found by
    /// the `id` among their attributes: the frontend's `EDITABLE_DOMAINS_WITH_ID`, and `person`.
    private static let editableDomains: Set<Domain> = [.scene, .automation, .script, .person]

    private var domain: Domain? {
        Domain(entityId: entity.entityId)
    }

    private var isAdmin: Bool {
        context.hass.user?.isAdmin == true
    }

    var body: some View {
        let place = context.hass.context(of: entity.entityId)
        Menu {
            if domain == .camera {
                // The camera's still as it is now, to save or send.
                ShareLink(
                    item: DashboardCameraSnapshot { [context, entityId = entity.entityId] in
                        await context.loadImageData(.camera(entityId: entityId))
                    },
                    preview: SharePreview(context.presenter.name(entityId: entity.entityId, entity: entity))
                ) {
                    Label(context.strings.moreInfoDownloadSnapshot, systemSymbol: .squareAndArrowDown)
                }
            }
            Button {
                onOpen(.addTo)
            } label: {
                Label(context.strings.moreInfoAddTo, systemSymbol: .plusSquareOnSquare)
            }
            if isAdmin {
                Divider()
                if Self.hasFavorites(entity) {
                    favorites
                    Divider()
                }
                if let device = place.device {
                    Button {
                        // Onto the details, when the host draws the device's page.
                        DashboardMoreInfoPageLink(
                            entityId: entity.entityId,
                            context: context,
                            destination: configDestination,
                            push: push
                        ).open(RelatedItemKind.device.settingsPath(for: device.id) ?? "")
                    } label: {
                        Label(context.strings.moreInfoDeviceInfo, systemSymbol: .laptopcomputerAndIphone)
                    }
                }
                if let domain, Self.editableDomains.contains(domain),
                   let id = entity.attributes.dictionary["id"] as? String {
                    Button {
                        context.perform(.navigate(path: "/config/\(domain.rawValue)/edit/\(id)"))
                    } label: {
                        Label(context.strings.moreInfoEditEntity(domain.rawValue), systemSymbol: .pencil)
                    }
                }
                Button {
                    onOpen(.related)
                } label: {
                    Label(context.strings.moreInfoRelated, systemSymbol: .link)
                }
                Button {
                    onOpen(.details)
                } label: {
                    Label(context.strings.moreInfoDetails, systemSymbol: .infoCircle)
                }
            }
        } label: {
            Image(systemSymbol: .ellipsis)
        }
        .accessibilityLabel(context.strings.moreInfoMenu)
    }

    /// The entries about what the details keep at hand: editing it, going back to what the entity
    /// comes with (once it has favourites of its own), and giving it to others.
    @ViewBuilder private var favorites: some View {
        let isLight = domain == .light
        Button {
            onOpen(.favorites)
        } label: {
            Label(
                isLight ? context.strings.favoritesEditColors : context.strings.moreInfoEditFavorites,
                systemSymbol: .pencil
            )
        }
        Button(action: onResetFavorites) {
            Label(
                isLight ? context.strings.favoritesResetColors : context.strings.moreInfoResetFavorites,
                systemSymbol: .arrowCounterclockwise
            )
        }
        .disabled(!canResetFavorites)
        Button {
            onOpen(.copyFavorites)
        } label: {
            Label(context.strings.moreInfoCopyFavorites, systemSymbol: .docOnDoc)
        }
    }

    /// Whether an entity's details keep favourites: the colours of a light that has colours, the
    /// positions of a cover or a valve that can be set to one. The frontend's
    /// `getFavoritesDialogHandler`.
    static func hasFavorites(_ entity: HAEntity) -> Bool {
        !EntityFavorites.kinds(of: entity).isEmpty
    }
}

#Preview {
    if let entity = DashboardPreviewFixtures.context.states.entity("light.ceiling") {
        NavigationStack {
            Color.clear
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        DashboardMoreInfoMenu(entity: entity) { _ in }
                    }
                }
        }
        .environmentObject(DashboardPreviewFixtures.context)
    }
}
