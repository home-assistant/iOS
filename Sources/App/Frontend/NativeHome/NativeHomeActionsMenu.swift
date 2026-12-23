import SFSafeSymbols
import Shared
import SwiftUI

/// What the frontend keeps in a dashboard's overflow menu and in its sidebar: its search, Assist
/// and the editor of the page on screen. Assist is a screen of the app's; search and the editor
/// have no native version yet, and say so. The server's notifications have a bell of their own in
/// the bar, before this menu.
struct NativeHomeActionsMenu: View {
    @ObservedObject var viewModel: NativeHomeViewModel
    /// What the editor of the page on screen is called, or `nil` when there is none to open.
    let editTitle: String?
    let onEdit: () -> Void

    var body: some View {
        Menu {
            Button {
                viewModel.showSearch()
            } label: {
                Label(L10n.NativeHome.Menu.search, systemSymbol: .magnifyingglass)
            }
            if viewModel.hasAssist {
                Button {
                    viewModel.showAssist()
                } label: {
                    Label(L10n.NativeHome.Menu.assist, systemSymbol: .bubbleLeft)
                }
            }
            if let editTitle {
                Button(action: onEdit) {
                    Label(editTitle, systemSymbol: .pencil)
                }
            }
        } label: {
            Image(systemSymbol: .ellipsis)
        }
        // A bar button is the colour of the bar's other glyphs, not the accent's.
        .tint(.primary)
        .accessibilityLabel(L10n.NativeHome.Menu.label)
        // While the server is being reached, a spinner stands in the menu's place.
        .modifier(NativeHomeConnectingIndicator(message: viewModel.connectingMessage))
    }
}

#Preview {
    NavigationStack {
        Color.clear
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    NativeHomeActionsMenu(
                        viewModel: NativeHomeViewModel(server: ServerFixture.standard),
                        editTitle: "Edit overview",
                        onEdit: {}
                    )
                }
            }
    }
}
