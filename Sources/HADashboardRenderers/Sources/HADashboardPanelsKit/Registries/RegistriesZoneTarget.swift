import HADashboardUIKit
import SwiftUI

/// What the zone editor is opened on.
enum RegistriesZoneTarget: Identifiable {
    case new
    /// A new zone that starts at a place rather than at home.
    case newAt(latitude: Double, longitude: Double)
    case zone(ConfigZone)
    /// Home Assistant's own location, with what it is called, where it is and how wide.
    case home(name: String, data: [String: HADashboardValue])

    var id: String {
        switch self {
        case .new, .newAt: "new"
        case let .zone(zone): "zone-\(zone.id)"
        case .home: "home"
        }
    }
}
