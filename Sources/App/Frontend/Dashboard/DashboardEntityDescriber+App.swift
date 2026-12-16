import HAKit
import Shared
import SwiftUI

extension DashboardEntityDescriber {
    /// What this app knows about entities, for the dashboards of one server: the same icons,
    /// colours and words it shows them with everywhere else (the widgets, CarPlay, the watch).
    ///
    /// - Parameters:
    ///   - serverId: lets numeric states be shown with the precision the entity registry holds.
    ///   - icons: the server's component icons, read each time an icon is asked for.
    static func app(serverId: String, icons: DashboardComponentIcons) -> DashboardEntityDescriber {
        // Icons the font renamed since a configuration was written resolve as they do in the rest
        // of the app.
        DashboardIconNames.normalize = { $0.normalizingIconString }
        var describer = DashboardEntityDescriber()
        describer.icon = { entity in
            entity.getMDI(componentIcons: icons.map)
        }
        describer.domainIcon = { domain in
            domain.icon()
        }
        describer.isActive = { domain, state in
            EntityStateActive.isActive(domain: domain, state: state)
        }
        describer.iconColor = { domain, state, attributes in
            EntityIconColorProvider.iconColor(domain: domain, state: state, attributes: attributes)
        }
        describer.stateText = { entity in
            if let domain = Domain(rawValue: entity.domain) {
                return domain.contextualStateDescription(for: entity, serverId: serverId)
            }
            let state = entity.localizedState.leadingCapitalized
            if let unit = entity.attributes.dictionary["unit_of_measurement"] as? String, !unit.isEmpty {
                return "\(state) \(unit)"
            }
            return state
        }
        describer.stateName = { state, domain in
            Domain(rawValue: domain)?.localizedState(for: state) ?? Domain.localizedState(for: state, domain: domain)
        }
        return describer
    }
}
