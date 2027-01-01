import SwiftUI

/// The table a settings list draws, built away from the main actor and only when what it is built
/// from changes. Built in a page's `body` it was built again with every redraw, the page's push
/// among them.
@MainActor
final class ConfigTableModel<Table: Equatable & Sendable>: ObservableObject {
    /// `nil` until there is one.
    @Published private(set) var table: Table?
    private var version = 0

    /// Builds the table, and shows it unless a newer one was asked for meanwhile or it is the one
    /// already shown.
    func build(_ make: @escaping @Sendable () -> Table) async {
        version += 1
        let current = version
        let built = await Task.detached(priority: .userInitiated) { make() }.value
        if current == version, table != built {
            table = built
        }
    }
}
