import HADashboardPanelsKit
import Shared
import SwiftUI

/// A Z-Wave device's statistics (`dialog-zwave_js-node-statistics`), in a sheet with a navigation
/// stack of its own, followed over their subscription for as long as the sheet is shown: the
/// commands sent, received and dropped, the responses that timed out, the round-trip time and the
/// signal strength when the device reports them, then the last working route and the one before
/// it, each with its protocol, data rate, signal strength, where it failed and its repeaters.
struct ZWaveJSNodeStatisticsSheet<Host: DashboardIntegrationsHost>: View {
    @Environment(\.locale) private var locale
    @ObservedObject private var host: Host
    private let deviceId: String
    @State private var statistics: ZWaveJSNodeStatistics?

    init(host: Host, deviceId: String) {
        self.host = host
        self.deviceId = deviceId
    }

    var body: some View {
        IntegrationPageScroll {
            HAGroupedList {
                figure(
                    FrontendStrings.uiPanelConfigZwaveJsNodeStatisticsCommandsTxLabel,
                    FrontendStrings.uiPanelConfigZwaveJsNodeStatisticsCommandsTxTooltip,
                    statistics?.commandsTX
                )
                figure(
                    FrontendStrings.uiPanelConfigZwaveJsNodeStatisticsCommandsRxLabel,
                    FrontendStrings.uiPanelConfigZwaveJsNodeStatisticsCommandsRxTooltip,
                    statistics?.commandsRX
                )
                figure(
                    FrontendStrings.uiPanelConfigZwaveJsNodeStatisticsCommandsDroppedTxLabel,
                    FrontendStrings.uiPanelConfigZwaveJsNodeStatisticsCommandsDroppedTxTooltip,
                    statistics?.commandsDroppedTX
                )
                figure(
                    FrontendStrings.uiPanelConfigZwaveJsNodeStatisticsCommandsDroppedRxLabel,
                    FrontendStrings.uiPanelConfigZwaveJsNodeStatisticsCommandsDroppedRxTooltip,
                    statistics?.commandsDroppedRX
                )
                figure(
                    FrontendStrings.uiPanelConfigZwaveJsNodeStatisticsTimeoutResponseLabel,
                    FrontendStrings.uiPanelConfigZwaveJsNodeStatisticsTimeoutResponseTooltip,
                    statistics?.timeoutResponse
                )
                if let rtt = statistics?.rtt, rtt != 0 {
                    row(
                        FrontendStrings.uiPanelConfigZwaveJsNodeStatisticsRttLabel,
                        FrontendStrings.uiPanelConfigZwaveJsNodeStatisticsRttTooltip,
                        rtt.formatted(.number.locale(locale))
                    )
                }
                if let rssi = statistics?.rssi, rssi != 0 {
                    row(
                        FrontendStrings.uiPanelConfigZwaveJsNodeStatisticsRssiLabel,
                        FrontendStrings.uiPanelConfigZwaveJsNodeStatisticsRssiTooltip,
                        signal(rssi, withUnit: false)
                    )
                }
            }
            if let route = statistics?.lwr {
                routeList(FrontendStrings.uiPanelConfigZwaveJsNodeStatisticsLwr, route)
            }
            if let route = statistics?.nlwr {
                routeList(FrontendStrings.uiPanelConfigZwaveJsNodeStatisticsNlwr, route)
            }
        }
        .navigationTitle(FrontendStrings.uiPanelConfigZwaveJsNodeStatisticsTitle)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                CloseButton()
            }
        }
        .task(id: deviceId) {
            for await message in host.integrationsEvents(.zwaveJS(.nodeStatistics(deviceId: deviceId))) {
                statistics = ZWaveJSNodeStatistics(value: message)
            }
        }
    }

    private func figure(_ label: String, _ tooltip: String, _ number: Int?) -> some View {
        row(label, tooltip, number.map { $0.formatted(.number.locale(locale)) } ?? "")
    }

    private func row(_ label: String, _ tooltip: String, _ value: String) -> some View {
        HStack(spacing: DesignSystem.Spaces.two) {
            HAListItemText(headline: label, supportingText: tooltip, wrapsSupportingText: true)
                .frame(maxWidth: .infinity, alignment: .leading)
            Text(value)
                .monospacedDigit()
                .multilineTextAlignment(.trailing)
        }
        .haFont(.system(size: 14))
        .padding(DesignSystem.Spaces.oneAndHalf)
        .haThemedText()
        .background(Color.haCardBackground)
        .accessibilityElement(children: .combine)
    }

    private func routeList(_ title: String, _ route: ZWaveJSRouteStatistics) -> some View {
        HAGroupedList(header: title) {
            row(
                FrontendStrings.uiPanelConfigZwaveJsRouteStatisticsProtocolLabel,
                FrontendStrings.uiPanelConfigZwaveJsRouteStatisticsProtocolTooltip,
                ZWaveJSWords.routeProtocol(route.protocolDataRate)
            )
            row(
                FrontendStrings.uiPanelConfigZwaveJsRouteStatisticsDataRateLabel,
                FrontendStrings.uiPanelConfigZwaveJsRouteStatisticsDataRateTooltip,
                ZWaveJSWords.routeDataRate(route.protocolDataRate)
            )
            if let rssi = route.rssi, rssi != 0 {
                row(
                    FrontendStrings.uiPanelConfigZwaveJsRouteStatisticsRssiLabel,
                    FrontendStrings.uiPanelConfigZwaveJsRouteStatisticsRssiTooltip,
                    signal(rssi, withUnit: true)
                )
            }
            row(
                FrontendStrings.uiPanelConfigZwaveJsRouteStatisticsRouteFailedBetweenLabel,
                FrontendStrings.uiPanelConfigZwaveJsRouteStatisticsRouteFailedBetweenTooltip,
                failedBetween(route)
            )
            row(
                FrontendStrings.uiPanelConfigZwaveJsRouteStatisticsRepeatersLabel,
                FrontendStrings.uiPanelConfigZwaveJsRouteStatisticsRepeatersTooltip,
                repeaters(route)
            )
        }
    }

    /// A signal strength (`_computeRSSI`): the figure, or why there is none.
    private func signal(_ rssi: Int, withUnit: Bool) -> String {
        switch ZWaveJSSignalStrength(rssi: rssi) {
        case let .dBm(figure): withUnit ? "\(figure) \(FrontendStrings.uiPanelConfigZwaveJsRssiUnit)" : String(figure)
        case .error(.notAvailable): FrontendStrings.uiPanelConfigZwaveJsRssiRssiErrorNotAvailable
        case .error(.receiverSaturated): FrontendStrings.uiPanelConfigZwaveJsRssiRssiErrorReceiverSaturated
        case .error(.noSignalDetected): FrontendStrings.uiPanelConfigZwaveJsRssiRssiErrorNoSignalDetected
        }
    }

    /// The device's name as the registry has it (`_computeDeviceNameById`).
    private func name(_ deviceId: String) -> String {
        host.context.hass.devices[deviceId]?.displayName ?? "unknown device"
    }

    private func failedBetween(_ route: ZWaveJSRouteStatistics) -> String {
        guard let between = route.routeFailedBetween, between.count == 2 else {
            return FrontendStrings.uiPanelConfigZwaveJsRouteStatisticsRouteFailedBetweenNotApplicable
        }
        return "\(name(between[0])) ↔ \(name(between[1]))"
    }

    private func repeaters(_ route: ZWaveJSRouteStatistics) -> String {
        guard !route.repeaters.isEmpty else {
            return FrontendStrings.uiPanelConfigZwaveJsRouteStatisticsRepeatersDirect
        }
        return route.repeaters.enumerated().map { index, repeater in
            let rssi = route.repeaterRSSI.indices.contains(index)
                ? signal(route.repeaterRSSI[index], withUnit: true)
                : ""
            return "\(name(repeater)): \(rssi)"
        }
        .joined(separator: "\n")
    }
}

#Preview {
    NavigationStack {
        ZWaveJSNodeStatisticsSheet(host: DashboardIntegrationsPreviewFixtures.host(), deviceId: "zwave-plug")
    }
}
