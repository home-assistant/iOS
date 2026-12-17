import HAKit
import Shared
import SwiftUI

extension DashboardEntityDescriber {
    /// What this app knows about entities, for the dashboards of one server: the same icons it
    /// shows them with everywhere else (the widgets, CarPlay, the watch).
    ///
    /// - Parameter icons: the server's component icons, read each time an icon is asked for.
    static func app(icons: DashboardComponentIcons) -> DashboardEntityDescriber {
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
        return describer
    }
}
