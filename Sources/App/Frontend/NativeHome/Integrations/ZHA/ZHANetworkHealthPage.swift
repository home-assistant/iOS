import HADashboardPanelsKit
import Shared
import SwiftUI

/// The network health page of the Zigbee panel (`zha-network-health-page`): how many devices are
/// in each band of signal strength, the devices that need attention (offline, or never set up),
/// and what is worth a look (a weak signal, a low battery), each device leading to its page. The
/// frontend opens the two "worth a look" findings on sub-pages; here their devices are listed
/// under them.
struct ZHANetworkHealthPage<Host: DashboardIntegrationsHost>: View {
    @ObservedObject private var host: Host
    @State private var state = DashboardSystemLoadState<ZHANetworkHealth>.loading
    @State private var registryDevices: [ConfigDevice] = []
    @State private var registryEntities: [ConfigEntity] = []
    @State private var pushed: String?

    init(host: Host) {
        self.host = host
    }

    var body: some View {
        Group {
            switch state {
            case .loading:
                DashboardSystemLoadingView(failure: nil)
            case .failed:
                DashboardSystemLoadingView(failure: .some(FrontendStrings.uiPanelConfigZhaNetworkHealthLoadingError))
            case let .loaded(health):
                content(health)
            }
        }
        .navigationTitle(FrontendStrings.uiPanelConfigZhaNetworkHealthTitle)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    pushed = ZHARoute.visualization(deviceId: nil).address
                } label: {
                    Label(
                        FrontendStrings.uiPanelConfigZhaNetworkHealthShowMap,
                        systemSymbol: .point3ConnectedTrianglepathDotted
                    )
                }
            }
        }
        .integrationPush($pushed) { _ in host.presentUnavailable(FrontendStrings.uiPanelConfigZhaNetworkHealthShowMap) }
        .task {
            await load()
        }
    }

    private func content(_ health: ZHANetworkHealth) -> some View {
        let found = findings(health)
        let counts = health.bandCounts
        let attention = ZHANetworkHealth.attentionCount(found)
        return IntegrationPageScroll {
            HAGroupedList(header: FrontendStrings.uiPanelConfigZhaNetworkHealthNetworkTitle) {
                if health.devices.isEmpty {
                    HAGroupedListNote(FrontendStrings.uiPanelConfigZhaNetworkHealthNoDevices)
                }
                ForEach(ZHASignalBand.barBands.filter { (counts[$0] ?? 0) > 0 }, id: \.self) { band in
                    HStack(spacing: DesignSystem.Spaces.one) {
                        Circle()
                            .fill(color(of: band))
                            .frame(width: 10, height: 10)
                        Text(ZHAWords.signalBand(band, counts[band] ?? 0))
                        Spacer(minLength: .zero)
                    }
                    .haFont(.system(size: 14))
                    .padding(DesignSystem.Spaces.oneAndHalf)
                    .haThemedText()
                    .background(Color.haCardBackground)
                }
            }
            Text(FrontendStrings.uiPanelConfigZhaNetworkHealthSnapshot)
                .haFont(.system(size: 14))
                .foregroundStyle(.secondary)
            if attention > 0 {
                HAGroupedList(header: FrontendStrings.format(
                    FrontendStrings.uiPanelConfigZhaNetworkHealthAttentionTitle,
                    ["count": attention]
                )) {
                    ForEach(ZHAHealthFinding.needsAttention, id: \.self) { finding in
                        ForEach(found[finding] ?? []) { device in
                            row(device, finding: finding, health: health)
                        }
                    }
                }
            }
            ForEach(ZHAHealthFinding.worthALook.filter { found[$0]?.isEmpty == false }, id: \.self) { finding in
                HAGroupedList(header: header(finding, count: found[finding]?.count ?? 0)) {
                    ForEach(found[finding] ?? []) { device in
                        row(device, finding: finding, health: health)
                    }
                }
                Text(
                    finding == .weakSignal ? FrontendStrings
                        .uiPanelConfigZhaNetworkHealthWeakSignalTip : FrontendStrings
                        .uiPanelConfigZhaNetworkHealthLowBatteryTip
                )
                .haFont(.system(size: 14))
                .foregroundStyle(.secondary)
            }
        }
        .refreshable {
            await load()
        }
    }

    private func header(_ finding: ZHAHealthFinding, count: Int) -> String {
        FrontendStrings.format(
            finding == .weakSignal
                ? FrontendStrings.uiPanelConfigZhaNetworkHealthWeakSignalCount
                : FrontendStrings.uiPanelConfigZhaNetworkHealthLowBatteryCount,
            ["count": count]
        )
    }

    private func color(of band: ZHASignalBand) -> Color {
        switch band {
        case .strong: .haSuccessColor
        case .fair: .haWarningColor
        case .weak: .haErrorColor
        case .offline, .unknown: .secondary
        }
    }

    private func row(_ device: ZHADevice, finding: ZHAHealthFinding, health: ZHANetworkHealth) -> some View {
        var facts = [ZHAWords.finding(finding)]
        if finding == .weakSignal, let lqi = health.linkQuality(of: device) {
            facts.append(FrontendStrings.format(
                FrontendStrings.uiPanelConfigZhaNetworkHealthLqiValue,
                ["lqi": HANumberInput.text(of: lqi)]
            ))
        }
        if finding == .lowBattery, let level = batteryLevel(device) {
            facts.append("\(HANumberInput.text(of: level))%")
        }
        if let parent = health.parents[device.ieee] {
            facts.append(FrontendStrings.format(
                FrontendStrings.uiPanelConfigZhaNetworkHealthViaRouter,
                ["router": parent]
            ))
        }
        if let battery = ZHANetworkHealth.isBatteryPowered(device) {
            facts
                .append(
                    battery ? FrontendStrings.uiPanelConfigZhaNetworkHealthPowerBattery : FrontendStrings
                        .uiPanelConfigZhaNetworkHealthPowerMains
                )
        }
        return IntegrationLinkRow(
            path: ZHARoute.device(ieee: device.ieee, tab: nil).address,
            headline: device.displayName,
            supportingText: facts.joined(separator: " · "),
            onUnavailable: { host.presentUnavailable(device.displayName) }
        )
    }

    /// The battery percentage of a device: the state of its entity whose device class is
    /// `battery`, when it is a number.
    private func batteryLevel(_ device: ZHADevice) -> Double? {
        let states = host.context.hass.states
        return device.entities.compactMap(\.entityId).compactMap { states[$0] }
            .first { $0.attributes["device_class"]?.stringValue == "battery" }
            .flatMap { Double($0.state) }
    }

    private func findings(_ health: ZHANetworkHealth) -> [ZHAHealthFinding: [ZHADevice]] {
        let withEntities = Set(registryEntities.compactMap(\.deviceId))
        let disabled = Set(registryDevices.filter { $0.disabledBy != nil }.map(\.id))
        return health.findings(
            batteryLevel: batteryLevel,
            isDisabled: { $0.deviceRegistryId.map(disabled.contains) ?? false },
            hasRegisteredEntities: { $0.deviceRegistryId.map(withEntities.contains) ?? false }
        )
    }

    private func load() async {
        if case let .success(value) = await host.config(.devices) {
            registryDevices = ConfigDevice.list(from: value)
        }
        if case let .success(value) = await host.config(.entities) {
            registryEntities = ConfigEntity.list(from: value)
        }
        switch await host.integrations(.zha(.devices)) {
        case let .success(value):
            state = .loaded(ZHANetworkHealth(devices: ZHADevice.list(from: value)))
        case let .failure(failure):
            if state.value == nil {
                state = .failed(failure.message)
            }
        }
    }
}

#Preview {
    let host = DashboardIntegrationsPreviewFixtures.host()
    return NavigationStack {
        ZHANetworkHealthPage(host: host)
    }
    .environmentObject(host.context)
}
