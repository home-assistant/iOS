import HADashboardPanelsKit
import Shared
import SwiftUI

/// A device no integration has set up (`dialog-lorawan-device`), in a sheet under the system's
/// bar: why, what the network knows of it, and the gateways that heard its last uplink.
struct LoRaWANDeviceView<Host: DashboardIntegrationsHost>: View {
    @Environment(\.dashboardPanelNow) private var now
    @Environment(\.locale) private var locale
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var host: Host
    @ObservedObject var model: LoRaWANPanelModel
    /// The device as it was when the sheet opened; what the server says of it since is drawn.
    let device: LoRaWANDevice

    var body: some View {
        let device = model.current(device)
        // The times say how long ago it was, on a network that may say nothing for hours.
        TimelineView(.periodic(from: .now, by: 30)) { timeline in
            let now = now ?? timeline.date
            HAInsetList {
                Section {
                    if let explanation = device.support.explanation {
                        IntegrationNoticeRow(explanation, kind: .info)
                    }
                    if let model = device.model {
                        Text(model)
                            .haTextStyle(.secondary)
                    }
                }
                Section {
                    Button {
                        dismiss()
                        host.context.perform(.navigate(path: device.connection.entryAddress))
                    } label: {
                        LabeledContent(FrontendStrings.uiPanelConfigLorawanConnection) {
                            HStack(spacing: DesignSystem.Spaces.half) {
                                Text(device.connection.title)
                                Image(systemSymbol: .chevronForward)
                                    .font(.footnote.weight(.semibold))
                                    .haTextStyle(.tertiary)
                                    .accessibilityHidden(true)
                            }
                        }
                    }
                    .haTextTint()
                    LabeledContent(FrontendStrings.uiPanelConfigLorawanDevEui) {
                        Text(device.devEUI)
                            .textSelection(.enabled)
                    }
                    LabeledContent(FrontendStrings.uiPanelConfigLorawanApplication, value: device.applicationId ?? "—")
                    LabeledContent(
                        FrontendStrings.uiPanelConfigLorawanLastUplink,
                        value: LoRaWANWords.time(device.lastUplink, now: now, locale: locale)
                    )
                    LabeledContent(
                        FrontendStrings.uiPanelConfigLorawanLastJoin,
                        value: LoRaWANWords.time(device.lastJoin, now: now, locale: locale)
                    )
                    LabeledContent(
                        FrontendStrings.uiPanelConfigLorawanLastStatus,
                        value: LoRaWANWords.time(device.lastStatus, now: now, locale: locale)
                    )
                    if let margin = device.downlinkMargin {
                        LabeledContent(
                            FrontendStrings.uiPanelConfigLorawanDownlinkMargin,
                            value: LoRaWANSignalUnit.decibels.text(margin)
                        )
                    }
                }
                Section(FrontendStrings.uiPanelConfigLorawanGateways) {
                    if device.receptions.isEmpty {
                        Text(FrontendStrings.uiPanelConfigLorawanNotObserved)
                            .haTextStyle(.secondary)
                    }
                    ForEach(Array(device.receptions.enumerated()), id: \.offset) { _, reception in
                        VStack(alignment: .leading, spacing: 2) {
                            Text(reception.gatewayId)
                                .haTextStyle(.primary)
                            Text(reception.signal)
                                .haFont(.footnote)
                                .haTextStyle(.secondary)
                        }
                        .accessibilityElement(children: .combine)
                    }
                }
            }
        }
        .navigationTitle(device.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                CloseButton()
            }
        }
    }
}

#Preview {
    NavigationStack {
        if let device = LoRaWANNetwork(value: DashboardLoRaWANPreviewServer.network).devices.dropFirst(2).first {
            LoRaWANDeviceView(
                host: DashboardIntegrationsPreviewFixtures.host(),
                model: LoRaWANPanelModel(),
                device: device
            )
        }
    }
    .environment(\.dashboardPanelNow, DashboardSystemPreviewServer.now)
}
