import Shared

@available(iOS 18, macOS 15, *)
extension Toast {
    /// What the server has to say to its users, as a toast that opens what there is to read about it.
    init(serverAlert alert: ServerAlert) {
        self.init(
            id: alert.id,
            symbol: .exclamationmarkTriangleFill,
            symbolForegroundStyle: (.white, .orange),
            title: L10n.Alerts.ServerAlert.title,
            message: alert.message,
            action: {
                URLOpener.shared.open(alert.url, options: [:], completionHandler: nil)
            },
            actionTitle: L10n.SettingsDetails.learnMore,
            // Stays until the user opens it or puts it away.
            style: .persistent
        )
    }
}
