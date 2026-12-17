import SFSafeSymbols
import Shared
import SwiftUI

/// What the frontend keeps in a dashboard's overflow menu and in its sidebar: its search, Assist,
/// the server's notifications and the editor of the page on screen. The notifications are a
/// screen of the app's; the others open in the frontend, over the page the native view is showing.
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
            Button {
                viewModel.showNotifications()
            } label: {
                Label(
                    viewModel.notifications.isEmpty
                        ? L10n.NativeHome.Menu.notifications
                        : L10n.NativeHome.Menu.notificationsCount(viewModel.notifications.count),
                    systemSymbol: viewModel.notifications.isEmpty ? .bell : .bellBadge
                )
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
                // The dot the frontend puts on its menu button while there are notifications.
                .overlay(alignment: .topTrailing) {
                    if !viewModel.notifications.isEmpty {
                        Circle()
                            .fill(Color.haWarningColor)
                            .frame(width: 8, height: 8)
                            .offset(x: 6, y: -6)
                            .accessibilityHidden(true)
                    }
                }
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
