import HADashboardUIKit
import SwiftUI

/// An entry's system options (`dialog-config-entry-system-options`): whether the entities its
/// integration adds are enabled, and whether Home Assistant polls it. When the server says the
/// change needs a restart, the page says so before it leaves.
struct RegistriesConfigEntrySystemOptionsPage<Host: DashboardRegistriesHost>: View {
    @Environment(\.registriesStrings) private var strings
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject var host: Host
    let details: RegistriesConfigEntryDetails
    var onDone: () -> Void = {}
    @State private var isSayingToRestart = false
    @State private var restartSaid: CheckedContinuation<Void, Never>?

    var body: some View {
        let integration = context.presenter.integrationName(details.entry.domain)
        RegistriesFormPage(
            host: host,
            title: strings.entries.systemOptionsTitle(integration),
            fields: RegistriesConfigEntryEditor.systemOptionsFields,
            data: RegistriesConfigEntryEditor.systemOptionsData(of: details),
            labels: RegistriesConfigEntryEditor.systemOptionsLabels(strings.entries),
            helpers: RegistriesConfigEntryEditor.systemOptionsHelpers(strings.entries, integration: integration),
            saveTitle: strings.entries.systemOptionsUpdate,
            needsChange: true,
            save: { data in
                await save(data)
            },
            onDone: onDone
        )
        .alert(strings.entries.restartHomeAssistant, isPresented: $isSayingToRestart) {
            Button(strings.ok, role: .cancel) {}
        }
        .onChange(of: isSayingToRestart) { isShown in
            if !isShown {
                restartSaid?.resume()
                restartSaid = nil
            }
        }
    }

    private func save(_ data: [String: HADashboardValue]) async -> String? {
        let request = RegistriesConfigEntryEditor.systemOptionsRequest(data, entryId: details.entry.entryId)
        switch await host.registries(request) {
        case let .success(answer):
            if RegistriesConfigEntryDetails.requiresRestart(answer) {
                // The dialog waits for the notice to be read before it closes.
                await withCheckedContinuation { continuation in
                    restartSaid = continuation
                    isSayingToRestart = true
                }
            }
            return nil
        case let .failure(error):
            return error.message ?? ""
        }
    }
}

#Preview {
    let host = DashboardRegistriesPreviewHost()
    return NavigationStack {
        RegistriesConfigEntrySystemOptionsPage(
            host: host,
            details: RegistriesConfigEntryDetails(
                entry: ConfigEntry(entryId: "hue", domain: "hue", title: "Hue Bridge"),
                disablesPolling: true
            )
        )
    }
    .environmentObject(host.context)
}
