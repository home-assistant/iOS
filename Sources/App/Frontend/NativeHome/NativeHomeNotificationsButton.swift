import Shared
import SwiftUI

/// The bell in the native home's bar: it opens the server's notifications, with their count over it
/// in the user's accent colour.
///
/// The count is the native home's own, the one the screen it opens lists.
struct NativeHomeNotificationsButton: View {
    private enum Constants {
        static let iconSize: CGFloat = 24
    }

    @ObservedObject var viewModel: NativeHomeViewModel
    /// What this bell is called as a transition source, for the notifications to grow out of it.
    var sourceID: String?

    var body: some View {
        let count = viewModel.notifications.count
        Button {
            viewModel.showNotifications(from: sourceID)
        } label: {
            // The count is laid over the bell: the badge a bar gives its items is always the system's
            // red. The bell is the image itself and not a `Label`, whose icon the bar draws without
            // what is over it.
            MaterialDesignIconsImage.templateImage(icon: .bellIcon, size: Constants.iconSize)
                .overlay(alignment: .topTrailing) {
                    NativeTabBarNotificationsBadge(
                        count: count,
                        color: NativeHomeBadgeColors.background,
                        textColor: NativeHomeBadgeColors.text
                    )
                }
        }
        // The bell is the colour of the bar's other glyphs.
        .tint(.primary)
        .accessibilityLabel(FrontendStrings.uiNotificationDrawerTitle)
        .accessibilityValue(NativeTabBarNotificationsBadge.text(for: count))
    }
}

#Preview {
    NavigationStack {
        Color.clear
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    NativeHomeNotificationsButton(viewModel: NativeHomeViewModel(server: ServerFixture.standard))
                }
            }
    }
}
