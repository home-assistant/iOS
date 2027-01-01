import SwiftUI

private struct HomeEditingStringsKey: EnvironmentKey {
    static let defaultValue = HomeEditingStrings()
}

public extension EnvironmentValues {
    /// The words the editors around the home dashboard say. English unless the host sets its
    /// translations here.
    var homeEditingStrings: HomeEditingStrings {
        get { self[HomeEditingStringsKey.self] }
        set { self[HomeEditingStringsKey.self] = newValue }
    }
}
