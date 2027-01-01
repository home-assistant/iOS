import SwiftUI

private struct RegistriesIsPushedKey: EnvironmentKey {
    static let defaultValue = false
}

extension EnvironmentValues {
    /// Whether an editor was pushed on a stack rather than shown as the root of a sheet's: the
    /// stack's back button is then its one way out, and it draws no "Cancel" of its own.
    var registriesIsPushed: Bool {
        get { self[RegistriesIsPushedKey.self] }
        set { self[RegistriesIsPushedKey.self] = newValue }
    }
}
