import SFSafeSymbols
import Shared
import SwiftUI

/// The "more" menu of a native home screen: what the frontend's dashboard header offers in its
/// own overflow menu. Search and the editors are the frontend's; Assist is the app's.
struct NativeHomeActionsMenu: View {
    @ObservedObject var viewModel: NativeHomeViewModel
    /// The view of the home dashboard the menu is shown on, which decides what "Edit" edits.
    let viewPath: String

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
            if let editTitle = viewModel.editTitle(forViewPath: viewPath) {
                Button {
                    viewModel.edit()
                } label: {
                    Label(editTitle, systemSymbol: .pencil)
                }
            }
        } label: {
            Image(systemSymbol: .ellipsis)
        }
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
                        viewPath: NativeHomePath.overview
                    )
                }
            }
    }
}
