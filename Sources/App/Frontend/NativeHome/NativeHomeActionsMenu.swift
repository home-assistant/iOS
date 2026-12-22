import SFSafeSymbols
import Shared
import SwiftUI

/// What the frontend keeps in a dashboard's overflow menu and in its sidebar: Assist and the editor
/// of the page on screen. Assist is a screen of the app's; the editor has no native version yet,
/// and says so.
struct NativeHomeActionsMenu: View {
    @ObservedObject var viewModel: NativeHomeViewModel
    /// What the editor of the page on screen is called, or `nil` when there is none to open.
    let editTitle: String?
    let onEdit: () -> Void

    var body: some View {
        Menu {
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
        // Until the server has answered, a spinner stands in the menu's place.
        .modifier(NativeHomeConnectingIndicator(message: viewModel.statusMessage))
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
