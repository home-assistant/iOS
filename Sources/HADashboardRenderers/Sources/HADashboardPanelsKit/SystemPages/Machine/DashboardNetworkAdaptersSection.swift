import HADashboardUIKit
import SwiftUI

/// The adapters the integrations use (`ha-config-network` with `ha-network`): "Autoconfigure",
/// with the adapters Home Assistant detects under it, or the adapters ticked by hand, the default
/// one starred; and Save (`network/configure`), which applies after a restart.
struct DashboardNetworkAdaptersSection<Host: DashboardSystemPagesHost>: View {
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @Environment(\.dashboardSystemPagesStrings) private var pagesStrings
    @ObservedObject private var host: Host
    @State private var selection: NetworkAdaptersSelection
    @State private var isSaving = false
    @State private var error: String?

    init(host: Host, selection: NetworkAdaptersSelection) {
        self.host = host
        _selection = State(initialValue: selection)
    }

    private var strings: SystemPagesMachineStrings {
        pagesStrings.machine
    }

    private var system: DashboardSystemStrings {
        panelStrings.system
    }

    var body: some View {
        Section {
            if let error {
                HAAlertView(error, alertType: .error)
            }
            DashboardMachineCheckRow(
                title: system.networkAutoConfigure,
                description: "\(system.networkDetected): \(selection.detected)",
                hint: selection.isAutoConfigured ? strings.adapterAutoConfigureHint : nil,
                isOn: selection.isAutoConfigured
            ) { isOn in
                selection.setAutoConfigured(isOn)
            }
            if selection.listsAdapters {
                ForEach(selection.adapters) { adapter in
                    DashboardMachineCheckRow(
                        title: "\(strings.adapterAdapter): \(adapter.name)"
                            + (adapter.isDefault ? " ★ (\(strings.adapterDefault))" : ""),
                        description: adapter.addressList,
                        isOn: selection.isUsed(adapter)
                    ) { isOn in
                        selection.setUsed(isOn, adapter: adapter.name)
                    }
                }
            }
            Button {
                Task {
                    await save()
                }
            } label: {
                HStack {
                    Text(system.generalSave)
                    if isSaving {
                        Spacer()
                        ProgressView()
                    }
                }
            }
            .disabled(isSaving)
        } header: {
            Text(system.networkAdapter)
        } footer: {
            Text(system.networkAdapterInfo)
        }
    }

    private func save() async {
        isSaving = true
        error = nil
        defer { isSaving = false }
        if case let .failure(failure) = await host.systemPages(
            .configureNetworkAdapters(selection.configuredAdapters)
        ) {
            error = failure.message ?? failure.code ?? panelStrings.errorLabel
        }
    }
}

#Preview {
    List {
        DashboardNetworkAdaptersSection(
            host: SystemPagesMachineFixtures.host(),
            selection: NetworkAdaptersSelection(value: SystemPagesMachineFixtures.networkAdapters)
        )
    }
}
