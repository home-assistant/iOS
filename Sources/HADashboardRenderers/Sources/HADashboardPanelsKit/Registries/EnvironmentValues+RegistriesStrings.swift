import HADashboardUIKit
import SwiftUI

private struct RegistriesStringsKey: EnvironmentKey {
    static let defaultValue = RegistriesStrings()
}

public extension EnvironmentValues {
    /// The words the registry editors and dialogs say. English unless the host sets its
    /// translations here.
    var registriesStrings: RegistriesStrings {
        get { self[RegistriesStringsKey.self] }
        set { self[RegistriesStringsKey.self] = newValue }
    }
}
