import SwiftUI

private struct RegistriesShowsZoneMapKey: EnvironmentKey {
    static let defaultValue = true
}

extension EnvironmentValues {
    /// Whether the zone editor draws its map. Its tiles come from Apple's servers, so what draws
    /// the editor with no network, as the snapshot tests do, leaves the map out.
    var registriesShowsZoneMap: Bool {
        get { self[RegistriesShowsZoneMapKey.self] }
        set { self[RegistriesShowsZoneMapKey.self] = newValue }
    }
}
