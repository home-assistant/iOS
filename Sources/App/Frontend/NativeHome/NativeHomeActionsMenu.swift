import SFSafeSymbols
import Shared
import SwiftUI

/// The bar's actions in one "…" menu, where the system cannot put away by itself what the bar has
/// no room for (before iOS 27, and on the Mac), or would do so in another bar (the iPhone Duo's, at the
/// side): adding to Home Assistant, the search, Assist and the editor of the page on screen.
struct NativeHomeActionsMenu: View {
    @ObservedObject var viewModel: NativeHomeViewModel
    /// What the menu holds, in its order.
    let actions: [NativeHomeBarAction]
    /// What the editor of the page on screen is called, or `nil` when there is none to open.
    let editTitle: String?
    let onEdit: () -> Void
    /// Whether a spinner stands in the menu's place while the server is being reached: not where the
    /// bar has one elsewhere.
    var showsConnecting = true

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
        .modifier(NativeHomeConnectingIndicator(message: showsConnecting ? viewModel.connectingMessage : nil))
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
        .accessibilityLabel(FrontendStrings.uiPanelLovelaceEditorCardTileSectionsMoreName)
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
