import SFSafeSymbols
import Shared
import SwiftUI

/// What the frontend keeps in a dashboard's overflow menu: its search, Assist, and the editor of
/// the page on screen. Each opens in the frontend, over the page the native view is showing.
struct NativeHomeActionsMenu: View {
    @ObservedObject var viewModel: NativeHomeViewModel
    /// What the editor of the page on screen is called, or `nil` when there is none to open.
    let editTitle: String?
    let onEdit: () -> Void
    /// Shows the frontend's version of the view on screen, where there is a point in offering it:
    /// on a dashboard of the user's, which can hold cards the app has no native version of.
    var onShowWebVersion: (() -> Void)?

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
            if let onShowWebVersion {
                Divider()
                Button(action: onShowWebVersion) {
                    Label(L10n.NativeHome.Menu.showWebVersion, systemSymbol: .safari)
                }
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
                        editTitle: "Edit overview",
                        onEdit: {}
                    )
                }
            }
    }
}
