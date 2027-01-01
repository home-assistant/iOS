import SwiftUI

/// What the pages of Home Assistant Cloud share while the user goes between them, as the
/// frontend's `ha-config-cloud` keeps it for its pages: the address typed in one form and wanted in
/// the next, the message one page leaves for another, and whether the status changed.
@MainActor
final class DashboardCloudSession: ObservableObject {
    /// The address last typed, which the next form starts from (`cloud-email-changed`).
    @Published var email = ""
    /// What the sign-in page says on top, once: that the e-mail to reset a password was sent
    /// (`flash-message-changed`).
    @Published var flashMessage: String?
    /// Whether the user gave up waiting for an account to be confirmed, so the other pages are
    /// theirs again (`_autoLoginCancelled`).
    @Published var isAutoLoginCancelled = false
    /// Goes up each time a page changed something of the status (`ha-refresh-cloud-status`): the
    /// pages read it again.
    @Published private(set) var revision = 0

    func statusChanged() {
        revision += 1
    }
}
