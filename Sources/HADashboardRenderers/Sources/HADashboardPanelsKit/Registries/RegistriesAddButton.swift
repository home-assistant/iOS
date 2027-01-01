import SFSafeSymbols
import SwiftUI

/// The bar's button that adds to a registry: the frontend's floating "Create label" button, as
/// the system's plus.
struct RegistriesAddButton: ToolbarContent {
    let title: String
    let action: () -> Void

    var body: some ToolbarContent {
        ToolbarItem(placement: .primaryAction) {
            Button(action: action) {
                Label(title, systemSymbol: .plus)
            }
        }
    }
}
