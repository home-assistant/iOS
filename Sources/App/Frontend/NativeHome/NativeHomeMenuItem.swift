import Shared
import SwiftUI

/// The notifications bell and the "⋮" menu as items of the bar, after the tab's own buttons and
/// each in a container of its own rather than sharing theirs.
struct NativeHomeMenuItem: ToolbarContent {
    let viewModel: NativeHomeViewModel
    let editTitle: String?
    let onEdit: () -> Void
    /// What the bell is a transition source in: the one the pages' cards are sources in.
    @Environment(\.dashboardTransitionNamespace) private var transitionNamespace

    /// What the bell is called as a transition source, for the notifications that grow out of it.
    static let notificationsTransitionID = "nativeHomeNotifications"

    var body: some ToolbarContent {
        // The bell comes after the profile picture, which ends its own container, and before the
        // menu. Where a phone gathers its bars at the side it goes there with the picture.
        if #available(iOS 26.0, *), let transitionNamespace {
            // The notifications grow out of the bell.
            bell.matchedTransitionSource(id: Self.notificationsTransitionID, in: transitionNamespace)
        } else {
            bell
        }
        // On a phone that gathers its bars at the side, the menu stays in the bar across the top,
        // opposite the title: it is about the page, not one of the app's destinations.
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
    }

    private var bell: some ToolbarContent {
        ToolbarItem(placement: .topBarTrailing) {
            NativeHomeNotificationsButton(viewModel: viewModel)
        }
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
