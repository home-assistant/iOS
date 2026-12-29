import HADashboardPanelsKit
import Shared
import SwiftUI

/// The dialog that asks a Z-Wave device for its values again (`dialog-zwave_js-refresh-node-values`),
/// in a sheet with a navigation stack of its own: what it does, which values to ask for (all of
/// them, or one command class of those the device has, by name), the warning about battery-powered
/// devices, and the button that sends the request; then that it was sent (the device answers
/// later), or why it could not be.
struct ZWaveJSRefreshNodeValuesSheet<Host: DashboardIntegrationsHost>: View {
    private enum Status {
        case idle
        case sending
        case failed
        case requested
    }

    @ObservedObject private var host: Host
    private let deviceId: String
    @State private var status = Status.idle
    /// The command class to refresh; `-1` for every value (`ALL_VALUES`).
    @State private var commandClass = -1
    @State private var commandClasses: [(id: Int, name: String)] = []
    @State private var capabilitiesError: String?
    @State private var error: String?

    init(host: Host, deviceId: String) {
        self.host = host
        self.deviceId = deviceId
    }

    private var name: String {
        host.context.hass.devices[deviceId]?.displayName ?? ""
    }

    var body: some View {
        IntegrationPageScroll {
            switch status {
            case .idle:
                Text(FrontendStrings.format(
                    FrontendStrings.uiPanelConfigZwaveJsRefreshNodeValuesIntroduction,
                    ["device": name]
                ))
                if let capabilitiesError {
                    HAAlertView(
                        FrontendStrings
                            .format(
                                FrontendStrings.uiPanelConfigZwaveJsRefreshNodeValuesCapabilitiesFailed,
                                ["error": capabilitiesError]
                            ),
                        alertType: .warning
                    )
                }
                HASelect(
                    label: FrontendStrings.uiPanelConfigZwaveJsRefreshNodeValuesValuesToRefresh,
                    options: [HASelectOption(
                        id: -1,
                        title: FrontendStrings.uiPanelConfigZwaveJsRefreshNodeValuesAllValues
                    )]
                        + commandClasses.map { HASelectOption(id: $0.id, title: $0.name) },
                    selection: $commandClass
                )
                Text(FrontendStrings.uiPanelConfigZwaveJsRefreshNodeValuesBatteryDeviceWarning)
                    .italic()
            case .sending:
                HAProgressBar(label: FrontendStrings.format(
                    FrontendStrings.uiPanelConfigZwaveJsRefreshNodeValuesSending,
                    ["device": name]
                ))
                Text(FrontendStrings.format(
                    FrontendStrings.uiPanelConfigZwaveJsRefreshNodeValuesSending,
                    ["device": name]
                ))
            case .failed:
                HAAlertView(
                    [
                        FrontendStrings
                            .format(
                                FrontendStrings.uiPanelConfigZwaveJsRefreshNodeValuesRefreshFailed,
                                ["device": name]
                            ),
                        error,
                    ].compactMap { $0 }.joined(separator: "\n"),
                    alertType: .error
                )
            case .requested:
                HAAlertView(
                    FrontendStrings
                        .format(
                            FrontendStrings.uiPanelConfigZwaveJsRefreshNodeValuesRefreshRequested,
                            ["device": name]
                        ),
                    alertType: .success
                )
            }
        }
        .dashboardBottomButtons {
            if status == .idle {
                Button {
                    Task {
                        await refresh()
                    }
                } label: {
                    Text(FrontendStrings.uiPanelConfigZwaveJsRefreshNodeValuesStartRefresh)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.primaryButton)
            }
        }
        .navigationTitle(FrontendStrings.uiPanelConfigZwaveJsRefreshNodeValuesTitle)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                CloseButton()
            }
        }
        .task {
            switch await host.integrations(.zwaveJS(.nodeCapabilities(deviceId: deviceId))) {
            case let .success(value):
                // One choice per command class, even when several endpoints have it.
                var names: [Int: String] = [:]
                for capabilities in ZWaveJSEndpointCapability.byEndpoint(from: value).values {
                    for capability in capabilities {
                        names[capability.id] = capability.name
                    }
                }
                commandClasses = names.map { (id: $0.key, name: $0.value) }
                    .sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
            case let .failure(failure):
                capabilitiesError = failure.message ?? ""
            }
        }
    }

    private func refresh() async {
        status = .sending
        let request: ZWaveJSServerRequest = commandClass < 0
            ? .refreshNodeValues(deviceId: deviceId)
            : .refreshNodeCCValues(deviceId: deviceId, commandClassId: commandClass)
        switch await host.integrations(.zwaveJS(request)) {
        case .success:
            status = .requested
        case let .failure(failure):
            error = failure.message
            status = .failed
        }
    }
}

#Preview {
    NavigationStack {
        ZWaveJSRefreshNodeValuesSheet(host: DashboardIntegrationsPreviewFixtures.host(), deviceId: "zwave-5")
    }
}
