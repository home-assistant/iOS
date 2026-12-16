import Shared
import SwiftUI

/// The "⋮" menu as an item of the bar, after the tab's own buttons and in a container of its own
/// rather than sharing theirs.
struct NativeHomeMenuItem: ToolbarContent {
    let viewModel: NativeHomeViewModel
    let editTitle: String?
    let onEdit: () -> Void
    var onShowWebVersion: (() -> Void)?

    var body: some ToolbarContent {
        if #available(iOS 26.0, *) {
            ToolbarSpacer(.fixed, placement: .topBarTrailing)
        }
        ToolbarItem(placement: .topBarTrailing) {
            NativeHomeActionsMenu(
                viewModel: viewModel,
                editTitle: editTitle,
                onEdit: onEdit,
                onShowWebVersion: onShowWebVersion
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
