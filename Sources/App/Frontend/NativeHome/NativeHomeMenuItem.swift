import Shared
import SwiftUI

/// The "⋮" menu as an item of the bar, after the tab's own buttons and in a container of its own
/// rather than sharing theirs.
struct NativeHomeMenuItem: ToolbarContent {
    let viewModel: NativeHomeViewModel
    let editTitle: String?
    let onEdit: () -> Void

    var body: some ToolbarContent {
        // Where a phone gathers its bars at the side, the menu stays in the bar across the top,
        // opposite the title: it is about the page, not one of the app's destinations. The Mac has no
        // such bar, and its SDK no such modifier.
        #if targetEnvironment(macCatalyst)
        if #available(iOS 26.0, *) {
            ToolbarSpacer(.fixed, placement: .topBarTrailing)
        }
        menu
        #else
        if #available(iOS 27.1, *) {
            ToolbarSpacer(.fixed, placement: .topBarTrailing)
                .axisBehavior(.horizontalOnly)
            menu
                .axisBehavior(.horizontalOnly)
        } else {
            if #available(iOS 26.0, *) {
                ToolbarSpacer(.fixed, placement: .topBarTrailing)
            }
            menu
        }
        #endif
    }

    private var menu: some ToolbarContent {
        ToolbarItem(placement: .topBarTrailing) {
            NativeHomeActionsMenu(
                viewModel: viewModel,
                editTitle: editTitle,
                onEdit: onEdit
            )
        }
    }
}

#Preview {
    NavigationStack {
        Color.clear
            .toolbar {
                NativeHomeMenuItem(
                    viewModel: NativeHomeViewModel(server: ServerFixture.standard),
                    editTitle: "Edit overview",
                    onEdit: {}
                )
            }
    }
}
