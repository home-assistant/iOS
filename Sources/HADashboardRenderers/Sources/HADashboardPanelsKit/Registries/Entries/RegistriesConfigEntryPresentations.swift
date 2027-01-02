import HADashboardUIKit
import SwiftUI

/// What the menus of integrations' entries present, on the view that holds the menus: the alert
/// that asks or says something, the system options, the flow that sets an entry up again, and the
/// diagnostics that are opened.
struct RegistriesConfigEntryPresentations<Host: DashboardRegistriesHost>: ViewModifier {
    @Environment(\.registriesStrings) private var strings
    @Environment(\.openURL) private var openURL
    @ObservedObject var host: Host
    @ObservedObject var model: RegistriesConfigEntryActionsModel

    func body(content: Content) -> some View {
        content
            .alert(
                model.alert.map(title(of:)) ?? "",
                isPresented: Binding(get: { model.alert != nil }, set: { isPresented in
                    if !isPresented {
                        model.dismissed()
                    }
                }),
                presenting: model.alert
            ) { alert in
                if alert.asksForName {
                    TextField(strings.entries.renameInputLabel, text: $model.name)
                }
                buttons(of: alert)
            } message: { alert in
                if let message = message(of: alert) {
                    Text(message)
                }
            }
            .registriesSheet(host: host, item: $model.systemOptions) { details in
                RegistriesConfigEntrySystemOptionsPage(host: host, details: details) {
                    model.changed()
                }
            }
            .dashboardDataEntryFlow(host: host, start: $model.flow) { _ in
                model.changed()
            }
            .onChange(of: model.download) { url in
                if let url {
                    openURL(url)
                    model.download = nil
                }
            }
            .marketplaceUninstallOffer(host: host, deletedDomain: $model.deletedDomain)
    }

    @ViewBuilder
    private func buttons(of alert: RegistriesConfigEntryAlert) -> some View {
        switch alert {
        case .rename, .renameSubentry:
            Button(strings.ok) {
                model.confirm(alert)
            }
            Button(strings.cancel, role: .cancel) {}
        case .confirmDisable:
            Button(strings.entries.action(.disable), role: .destructive) {
                model.confirm(alert)
            }
            Button(strings.cancel, role: .cancel) {}
        case .confirmDelete, .confirmDeleteSubentry:
            Button(strings.delete, role: .destructive) {
                model.confirm(alert)
            }
            Button(strings.cancel, role: .cancel) {}
        case .confirmDeleteCredentials:
            Button(strings.remove, role: .destructive) {
                model.confirm(alert)
            }
            Button(strings.entries.credentialsKeep, role: .cancel) {}
        case .notice, .failure:
            Button(strings.ok, role: .cancel) {}
        }
    }

    private func title(of alert: RegistriesConfigEntryAlert) -> String {
        let words = strings.entries
        switch alert {
        case .rename: return words.renameDialog
        case .renameSubentry: return words.rename
        case let .confirmDisable(entry): return words.disableConfirmTitle(entry.title)
        case let .confirmDelete(entry, _): return words.deleteConfirmTitle(entry.title)
        case let .confirmDeleteSubentry(_, subentry): return words.deleteConfirmTitle(subentry.title)
        case .confirmDeleteCredentials: return words.credentialsDeleteTitle
        case let .notice(notice):
            switch notice {
            case .reloaded: return words.reloadConfirm
            case .reloadNeedsRestart: return words.reloadRestartConfirm
            case .disableNeedsRestart: return words.disableRestartConfirm
            case .enableNeedsRestart: return words.enableRestartConfirm
            case .deleteNeedsRestart: return words.restartConfirm
            }
        case let .failure(failure, message):
            switch failure {
            case .enabling: return words.disableError
            case .deletingCredentials: return words.credentialsDeleteError
            case .other: return message.isEmpty ? strings.unknownError : message
            }
        }
    }

    private func message(of alert: RegistriesConfigEntryAlert) -> String? {
        let words = strings.entries
        switch alert {
        case .rename, .renameSubentry, .notice: return nil
        case .confirmDisable: return words.disableConfirmText
        case .confirmDelete, .confirmDeleteSubentry: return words.deleteConfirmText
        case .confirmDeleteCredentials: return "\(words.credentialsDeletePrompt)\n\n\(words.credentialsDeleteDetail)"
        case let .failure(failure, message):
            if failure == .other {
                return nil
            }
            return message.isEmpty ? strings.unknownError : message
        }
    }
}

#Preview {
    let host = DashboardRegistriesPreviewHost()
    let model = RegistriesConfigEntryActionsModel(host: host, entryId: "hue")
    return NavigationStack {
        Button("Delete") {
            model.alert = .confirmDelete(
                ConfigEntry(entryId: "hue", domain: "hue", title: "Hue Bridge"),
                credentialsId: nil
            )
        }
        .modifier(RegistriesConfigEntryPresentations(host: host, model: model))
    }
    .environmentObject(host.context)
}
