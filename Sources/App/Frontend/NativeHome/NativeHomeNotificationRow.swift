import HADashboardUI
import Shared
import SwiftUI

/// One of the server's notifications: its title, its message, when it came and a way to dismiss
/// it. The app's side of the frontend's `persistent-notification-item`.
struct NativeHomeNotificationRow: View {
    let notification: NativeHomeNotification
    let now: Date
    let onDismiss: () -> Void

    @Environment(\.locale) private var locale

    private var createdText: String? {
        notification.createdAt.map { date in
            let formatter = RelativeDateTimeFormatter()
            formatter.locale = locale
            formatter.unitsStyle = .full
            return formatter.localizedString(for: date, relativeTo: now)
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spaces.oneAndHalf) {
            if let title = notification.title {
                Text(title)
                    .font(.headline)
            }
            HAMarkdownText(notification.message)
            HStack {
                if let createdText {
                    Text(createdText)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                Spacer(minLength: DesignSystem.Spaces.one)
                Button(L10n.NativeHome.Notifications.dismiss, action: onDismiss)
                    .buttonStyle(.borderless)
                    .font(.subheadline.weight(.medium))
            }
        }
        .padding(.vertical, DesignSystem.Spaces.half)
    }
}

#Preview {
    List {
        if let notification = NativeHomeNotification([
            "notification_id": "1",
            "title": "Login attempt failed",
            "message": "Login attempt or request with invalid authentication from **192.168.0.20**.",
            "created_at": "2026-12-17T08:00:00+00:00",
        ]) {
            NativeHomeNotificationRow(notification: notification, now: Date(), onDismiss: {})
        }
    }
}
