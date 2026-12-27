import HADashboardUIKit
import Shared
import SwiftUI

/// The server's notifications to its users, newest first, each dismissed by swiping it away. The
/// app's side of the frontend's `notification-drawer`, the panel its sidebar's bell opens.
struct NativeHomeNotificationsView: View {
    @ObservedObject var viewModel: NativeHomeViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.notifications.isEmpty {
                    HAEmptyStateView(icon: .bellOutlineIcon, heading: FrontendStrings.uiNotificationDrawerEmpty)
                } else {
                    TimelineView(.periodic(from: .now, by: 30)) { timeline in
                        List {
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
                        }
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
