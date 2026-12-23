import Shared
import SwiftUI

/// The notifications bell and the "⋮" menu as items of the bar, after the tab's own buttons and
/// each in a container of its own rather than sharing theirs.
struct NativeHomeMenuItem: ToolbarContent {
    let viewModel: NativeHomeViewModel
    let editTitle: String?
    let onEdit: () -> Void
    /// What this bell is called as a transition source, for the notifications to grow out of it.
    ///
    /// Every screen has a bell, and several screens are alive at once (each tab's, and the ones
    /// under a pushed one): a name they shared would leave the notifications with no one bell to
    /// grow out of, and they would come from the middle of the screen. Each screen names its own
    /// (``newNotificationsSourceID()``) and the one that was tapped is the one remembered.
    let notificationsSourceID: String
    /// What the bell is a transition source in: the one the pages' cards are sources in.
    @Environment(\.dashboardTransitionNamespace) private var transitionNamespace

    /// A name for one screen's bell, for the screen to keep for as long as it lives.
    static func newNotificationsSourceID() -> String {
        "nativeHomeNotifications.\(UUID().uuidString)"
    }

    var body: some ToolbarContent {
        // The bell comes after the profile picture, which ends its own container, and before the
        // menu. Where a phone gathers its bars at the side it goes there, under the picture. It is
        // there only while there are notifications: with none, there is nothing for it to open.
        if !viewModel.notifications.isEmpty {
            sourcedBell
        }
        // Word that the server is out of reach, where that is said in the bar.
        if viewModel.connectionStatus == .disconnected,
           NativeHomeConfiguration.shared.disconnectedStyle == .barButton {
            ToolbarItem(placement: .topBarTrailing) {
                NativeHomeDisconnectedButton(serverName: viewModel.server.info.name) {
                    Task {
                        await viewModel.reconnect()
                    }
                }
            }
        }
        // There the menu stays in the bar across the top, opposite the title: it is about the
        // page, not one of the app's destinations. The Mac has no such bar, and its SDK no such
        // modifier.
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

    /// The bell as what the notifications grow out of, where a bar's item can be that.
    @ToolbarContentBuilder private var sourcedBell: some ToolbarContent {
        if #available(iOS 26.0, *), let transitionNamespace {
            bell.matchedTransitionSource(id: notificationsSourceID, in: transitionNamespace)
        } else {
            bell
        }
    }

    private var bell: some ToolbarContent {
        ToolbarItem(placement: .topBarTrailing) {
            NativeHomeNotificationsButton(viewModel: viewModel, sourceID: notificationsSourceID)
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
                    onEdit: {},
                    notificationsSourceID: NativeHomeMenuItem.newNotificationsSourceID()
                )
            }
    }
}
