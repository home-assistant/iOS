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
            details(device)
            gateways(device)
        }
        .navigationTitle(device.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                CloseButton()
            }
        }
    }

    private func details(_ device: LoRaWANDevice) -> some View {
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
            LabeledContent(FrontendStrings.uiPanelConfigLorawanLastUplink, value: time(device.lastUplink))
            LabeledContent(FrontendStrings.uiPanelConfigLorawanLastJoin, value: time(device.lastJoin))
            LabeledContent(FrontendStrings.uiPanelConfigLorawanLastStatus, value: time(device.lastStatus))
            if let margin = device.downlinkMargin {
                LabeledContent(
                    FrontendStrings.uiPanelConfigLorawanDownlinkMargin,
                    value: LoRaWANSignalUnit.decibels.text(margin)
                )
            }
        }
    }

    private func gateways(_ device: LoRaWANDevice) -> some View {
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

    private func time(_ date: Date?) -> String {
        LoRaWANWords.time(date, now: now, locale: locale)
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
