import HADashboardUI
import Shared
import SwiftUI

/// The server's notifications to its users, newest first, each with a way to dismiss it. The
/// app's side of the frontend's `notification-drawer`, the panel its sidebar's bell opens.
struct NativeHomeNotificationsView: View {
    @ObservedObject var viewModel: NativeHomeViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.notifications.isEmpty {
                    HAEmptyStateView(icon: .bellOutlineIcon, heading: L10n.NativeHome.Notifications.empty)
                } else {
                    TimelineView(.periodic(from: .now, by: 30)) { timeline in
                        List {
                            ForEach(viewModel.notifications) { notification in
                                NativeHomeNotificationRow(notification: notification, now: timeline.date) {
                                    viewModel.dismiss(notification)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle(L10n.NativeHome.Notifications.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    CloseButton(alternativeAction: { dismiss() })
                        .tint(.primary)
                }
                // The frontend offers it once there is more than one to dismiss.
                if viewModel.notifications.count > 1 {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button(L10n.NativeHome.Notifications.dismissAll) {
                            viewModel.dismissAllNotifications()
                        }
                    }
                }
            }
        }
    }
}

#Preview {
    NativeHomeNotificationsView(viewModel: NativeHomeViewModel(server: ServerFixture.standard))
}
