import SFSafeSymbols
import Shared
import SwiftUI

/// The bar's actions in one "⋮" menu, where the system cannot put away by itself what the bar has
/// no room for (before iOS 27, and on the Mac): adding to Home Assistant, the search, Assist and
/// the editor of the page on screen. While the server is being reached, a spinner stands in the menu's place.
struct NativeHomeActionsMenu: View {
    @ObservedObject var viewModel: NativeHomeViewModel
    /// What the menu holds, in its order.
    let actions: [NativeHomeBarAction]
    /// What the editor of the page on screen is called, or `nil` when there is none to open.
    let editTitle: String?
    let onEdit: () -> Void

    var body: some View {
        Group {
            if actions.isEmpty {
                // Nothing to offer: only the spinner ever shows here.
                Color.clear
                    .frame(width: .zero, height: .zero)
            } else {
                menu
            }
        }
        // While the server is being reached, a spinner stands in the menu's place.
        .modifier(NativeHomeConnectingIndicator(message: viewModel.connectingMessage))
    }

    private var menu: some View {
        Menu {
            ForEach(actions) { action in
                NativeHomeBarActionControl(
                    viewModel: viewModel,
                    action: action,
                    editTitle: editTitle,
                    onEdit: onEdit
                )
            }
        } label: {
            Image(systemSymbol: .ellipsis)
        }
        // A bar button is the colour of the bar's other glyphs, not the accent's.
        .tint(.primary)
        .accessibilityLabel(L10n.NativeHome.Menu.label)
    }
}

#Preview {
    NavigationStack {
        Color.clear
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    NativeHomeActionsMenu(
                        viewModel: NativeHomeViewModel(server: ServerFixture.standard),
                        actions: NativeHomeBarAction.allCases,
                        editTitle: "Edit overview",
                        onEdit: {}
                    )
                }
            }
    }
}
