import HADashboardUIKit
import Shared
import SwiftUI

/// The server's notifications to its users, newest first, each dismissed by swiping it away. The
/// app's side of the frontend's `notification-drawer`, the panel its sidebar's bell opens.
///
/// It is the same over the native home and over the web frontend under the native tab bar: each
/// hands in where the notifications come from.
struct NativeHomeNotificationsView<Source: NativeHomeNotificationsSource>: View {
    @ObservedObject var viewModel: Source
    @Environment(\.dismiss) private var dismiss
    @Environment(\.layoutDirection) private var layoutDirection
    /// What fetches the pictures of the messages, for as long as the screen is up.
    @State private var pictures: NativeHomeMarkdownPictures

    /// - Parameter pictures: what fetches the messages' pictures, when it is not the source's own.
    init(viewModel: Source, pictures: NativeHomeMarkdownPictures? = nil) {
        self.viewModel = viewModel
        self._pictures = State(initialValue: pictures ?? viewModel.notificationPictures)
    }

    /// How a notification is dismissed, in words. Its row is swiped from its trailing edge, which
    /// is on the left where text runs from the right: the swipe is to the right there.
    static func swipeHint(for layoutDirection: LayoutDirection) -> String {
        layoutDirection == .rightToLeft
            ? L10n.NativeHome.Notifications.swipeToDismissRightToLeft
            : L10n.NativeHome.Notifications.swipeToDismiss
    }

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.notifications.isEmpty {
                    HAEmptyStateView(icon: .bellOutlineIcon, heading: FrontendStrings.uiNotificationDrawerEmpty)
                } else {
                    TimelineView(.periodic(from: .now, by: 30)) { timeline in
                        List {
                            Section {
                                ForEach(viewModel.notifications) { notification in
                                    NativeHomeNotificationRow(notification: notification, now: timeline.date)
                                        // Swiped away, as the system's own notifications are.
                                        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                            Button(role: .destructive) {
                                                viewModel.dismiss(notification)
                                            } label: {
                                                Label(
                                                    FrontendStrings.uiCardPersistentNotificationDismiss,
                                                    systemSymbol: .xmark
                                                )
                                            }
                                        }
                                }
                            } footer: {
                                Text(Self.swipeHint(for: layoutDirection))
                            }
                        }
                        .environment(\.haMarkdownImageLoader, pictures.loader)
                    }
                }
            }
            .navigationTitle(FrontendStrings.uiNotificationDrawerTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    CloseButton(alternativeAction: { dismiss() })
                        .tint(.primary)
                }
                // The frontend offers it once there is more than one to dismiss.
                if viewModel.notifications.count > 1 {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button(FrontendStrings.uiNotificationDrawerDismissAll) {
                            viewModel.dismissAllNotifications()
                        }
                    }
                }
            }
        }
        .haSoftTopEdge()
    }
}

#Preview {
    NativeHomeNotificationsView(viewModel: NativeHomeViewModel(server: ServerFixture.standard))
}
