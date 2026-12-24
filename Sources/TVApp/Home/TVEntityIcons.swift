import Foundation
import Shared

/// The icons the server's integrations give each kind of entity, as the frontend resolves them.
@MainActor
final class TVEntityIcons {
    /// The server's answer. Read each time an icon is asked for, so that what is drawn before it came
    /// is right the next time it is drawn.
    private final class Icons {
        var map: EntityComponentIconsMap = [:]
    }

    private let icons = Icons()

    /// Hands the icons to the dashboards.
    var describer: DashboardEntityDescriber {
        var describer = DashboardEntityDescriber()
        describer.icon = { [icons] entity in
            if let own = entity.attributes.icon, !own.isEmpty {
                return MaterialDesignIcons(serversideValueNamed: own, fallback: .bookmarkIcon)
            }
            let name = EntityIconResolver.icon(
                domain: entity.domain,
                deviceClass: entity.attributes.dictionary["device_class"] as? String,
                state: entity.state,
                attributes: entity.attributes.dictionary,
                map: icons.map
            )
            return MaterialDesignIcons(serversideValueNamed: name ?? "", fallback: .bookmarkIcon)
        }
        describer.domainIcon = { [icons] domain in
            let name = EntityIconResolver.componentDefaultIcon(
                domain: domain.rawValue,
                deviceClass: nil,
                map: icons.map
            )
            return MaterialDesignIcons(serversideValueNamed: name ?? "", fallback: .bookmarkIcon)
        }
        return describer
    }

    /// Asks the server for its icons. Those there were stay when it does not answer.
    func load(serverId: String) async {
        guard let reply = try? await GetEntityComponentIconsAppIntent(serverId: serverId).perform().value,
              let response = try? JSONDecoder().decode(Response.self, from: Data(reply.utf8)) else {
            return
        }
        icons.map = response.resources
    }

    private struct Response: Decodable {
        let resources: EntityComponentIconsMap
    }
}
