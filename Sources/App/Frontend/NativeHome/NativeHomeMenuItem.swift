import Shared
import SwiftUI

/// What a page of the native home has at the end of its bar, next to the tab's own buttons (the
/// profile picture is pinned to the edge after them, or comes first in a bar at the side): the
/// notifications bell, then the page's actions (adding to Home Assistant, the search, Assist, its
/// editor). Where the screen is wide each is a button of its own; where it is narrow, Assist and the
/// editor are in the system's overflow menu, with whatever else the bar has no room for, and with the
/// search in a bar that starts with a close button. Where the system has no such menu (before iOS 27,
/// and on the Mac) a narrow screen has every action in one "…" menu, whose place the spinner takes
/// while the server is being reached. Elsewhere the spinner is among the tab's own items
/// (``NativeHomeConnectingItem``).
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
    /// Whether the page offers to add to Home Assistant: the home, the user's dashboards and the
    /// energy page do, as in the frontend.
    var offersAdding = false
    /// Whether the bar is the one of a system without an overflow menu of its own, even where there
    /// is one.
    var usesLegacyItems = false
    /// What the bell is a transition source in: the one the pages' cards are sources in.
    @Environment(\.dashboardTransitionNamespace) private var transitionNamespace
    /// Whether the tab bar under the page already has the search tab.
    @Environment(\.nativeHomeTabBarHasSearch) private var tabBarHasSearch
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(\.nativeHomeHasVerticalBar) private var hasVerticalBar
    /// Whether the bar starts with the button that closes the page.
    @Environment(\.dashboardBarHasLeadingItems) private var hasLeadingItems

    /// What the bar offers here, in its order.
    private var actions: [NativeHomeBarAction] {
        NativeHomeBarAction.offered(
            canAdd: offersAdding && viewModel.canAdd,
            hasAssist: viewModel.hasAssist,
            hasEditor: editTitle != nil,
            tabBarHasSearch: tabBarHasSearch
        )
    }

    /// Whether the screen is as narrow as a phone's: anything but a wide one is.
    private var isCompact: Bool {
        horizontalSizeClass != .regular
    }

    /// A name for one screen's bell, for the screen to keep for as long as it lives.
    static func newNotificationsSourceID() -> String {
        "nativeHomeNotifications.\(UUID().uuidString)"
    }

    var body: some ToolbarContent {
        #if targetEnvironment(macCatalyst)
        legacyItems
        #else
        if #available(iOS 27.0, *), !usesLegacyItems {
            // The bell stays in the bar with the profile picture for as long as anything does. It is there only while
            // there are notifications.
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

    /// The bar before the system could put away what it has no room for: the bell, then one menu
    /// where the screen is narrow, or the buttons where it is wide.
    @ToolbarContentBuilder private var legacyItems: some ToolbarContent {
        // The bell comes after the profile picture, which ends its own container, and before the
        // menu. It is there only while there are notifications: with none, there is nothing for
        // it to open.
        if !viewModel.notifications.isEmpty {
            sourcedBell
        }
        disconnectedButton
        // With nothing to put in it, the menu's place is only there for the spinner.
        let menuActions = isCompact ? actions : []
        if !menuActions.isEmpty || viewModel.connectingMessage != nil {
            if #available(iOS 26.0, *) {
                ToolbarSpacer(.fixed, placement: .topBarTrailing)
            }
            menu(of: menuActions)
        }
        if !isCompact, !actions.isEmpty {
            if #available(iOS 26.0, *) {
                ToolbarSpacer(.fixed, placement: .topBarTrailing)
            }
            buttons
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
        NativeHomeBarActionItems(
            viewModel: viewModel,
            actions: actions,
            gathered: NativeHomeBarAction.gathered(
                actions,
                isCompact: isCompact,
                hasCloseButton: hasLeadingItems
            ),
            hasVerticalBar: hasVerticalBar,
            editTitle: editTitle,
            onEdit: onEdit
        )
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

    private var buttons: some ToolbarContent {
        ToolbarItemGroup(placement: .topBarTrailing) {
            ForEach(actions) { action in
                NativeHomeBarActionControl(
                    viewModel: viewModel,
                    action: action,
                    editTitle: editTitle,
                    onEdit: onEdit
                )
            }
        }
    }

    private func menu(of actions: [NativeHomeBarAction]) -> some ToolbarContent {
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
                    notificationsSourceID: NativeHomeMenuItem.newNotificationsSourceID(),
                    offersAdding: true
                )
            }
    }
}
