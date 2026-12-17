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

    let entity: HAEntity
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
                        context.perform(.navigate(path: RelatedItemKind.device.settingsPath(for: device.id) ?? ""))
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

    /// The entries about what the details keep at hand, none of which has a native version yet:
    /// each says so.
    @ViewBuilder private var favorites: some View {
        Button {
            context.perform(.unavailable(.favoritesEdit))
        } label: {
            Label(context.strings.moreInfoEditFavorites, systemSymbol: .pencil)
        }
        Button {
            context.perform(.unavailable(.favoritesReset))
        } label: {
            Label(context.strings.moreInfoResetFavorites, systemSymbol: .arrowCounterclockwise)
        }
        Button {
            context.perform(.unavailable(.favoritesCopy))
        } label: {
            Label(context.strings.moreInfoCopyFavorites, systemSymbol: .docOnDoc)
        }
    }

    /// Whether an entity's details keep favourites: the colours of a light that has colours, the
    /// positions of a cover or a valve that can be set to one. The frontend's
    /// `getFavoritesDialogHandler`.
    static func hasFavorites(_ entity: HAEntity) -> Bool {
        let attributes = entity.attributes.dictionary
        let features = (attributes["supported_features"] as? Int) ?? 0
        switch Domain(entityId: entity.entityId) {
        case .light:
            let modes = LightColorMode.modes(from: attributes["supported_color_modes"])
            return modes.supportColor || modes.contains(.colorTemperature)
        case .cover:
            return features & (CoverFeature.setPosition.rawValue | CoverFeature.setTiltPosition.rawValue) != 0
        case .valve:
            return features & ValveFeature.setPosition.rawValue != 0
        default:
            return false
        }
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
