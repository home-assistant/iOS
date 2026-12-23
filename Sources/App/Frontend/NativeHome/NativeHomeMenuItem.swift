import Shared
import SwiftUI

/// What a page of the native home has at the end of its bar, after the tab's own buttons: the
/// notifications bell, then the page's actions (the search, Assist, its editor), each a button of
/// its own for as long as the bar has room, with the system's overflow menu for the rest. Where
/// the system has no such menu (before iOS 27, and on the Mac) the actions are in one "⋮" menu,
/// whose place the spinner takes while the server is being reached. Elsewhere the spinner is among
/// the tab's own items (``NativeHomeConnectingItem``).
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
    /// Whether the actions are in one menu even where the bar has an overflow of its own, as on a
    /// system without one.
    var gathersActionsInOneMenu = false
    /// What the bell is a transition source in: the one the pages' cards are sources in.
    @Environment(\.dashboardTransitionNamespace) private var transitionNamespace
    /// Whether the tab bar under the page already has the search tab.
    @Environment(\.nativeHomeTabBarHasSearch) private var tabBarHasSearch

    /// What the bar offers here, in its order.
    private var actions: [NativeHomeBarAction] {
        NativeHomeBarAction.offered(
            hasAssist: viewModel.hasAssist,
            hasEditor: editTitle != nil,
            tabBarHasSearch: tabBarHasSearch
        )
    }

    /// A name for one screen's bell, for the screen to keep for as long as it lives.
    static func newNotificationsSourceID() -> String {
        "nativeHomeNotifications.\(UUID().uuidString)"
    }

    var body: some ToolbarContent {
        #if targetEnvironment(macCatalyst)
        legacyItems
        #else
        if #available(iOS 27.0, *), !gathersActionsInOneMenu {
            // The bell comes after the profile picture and stays in the bar with it for as long
            // as anything does. It is there only while there are notifications.
            if !viewModel.notifications.isEmpty {
                sourcedBell
                    .visibilityPriority(.high)
            }
            disconnectedButton
            // The actions stay in the bar across the top, opposite the title, where a phone
            // gathers its bars at the side: they are about the page, not the app's destinations.
            if #available(iOS 27.1, *) {
                ToolbarSpacer(.fixed, placement: .topBarTrailing)
                    .axisBehavior(.horizontalOnly)
                actionItems
                    .axisBehavior(.horizontalOnly)
            } else {
                ToolbarSpacer(.fixed, placement: .topBarTrailing)
                actionItems
            }
        } else {
            legacyItems
        }
        #endif
    }

    /// The bar before the system could put away what it has no room for: the bell, then one menu.
    @ToolbarContentBuilder private var legacyItems: some ToolbarContent {
        // The bell comes after the profile picture, which ends its own container, and before the
        // menu. It is there only while there are notifications: with none, there is nothing for
        // it to open.
        if !viewModel.notifications.isEmpty {
            sourcedBell
        }
        disconnectedButton
        // With nothing to offer, the menu's place is only there for the spinner.
        if !actions.isEmpty || viewModel.connectingMessage != nil {
            if #available(iOS 26.0, *) {
                ToolbarSpacer(.fixed, placement: .topBarTrailing)
            }
            menu
        }
    }

    /// Word that the server is out of reach, where that is said in the bar.
    @ToolbarContentBuilder private var disconnectedButton: some ToolbarContent {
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
    }

    #if !targetEnvironment(macCatalyst)
    @available(iOS 27.0, *)
    private var actionItems: NativeHomeBarActionItems {
        NativeHomeBarActionItems(viewModel: viewModel, actions: actions, editTitle: editTitle, onEdit: onEdit)
    }
    #endif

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
                actions: actions,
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
