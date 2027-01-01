import HADashboardUIKit
import SwiftUI

/// The network page of Home Assistant's settings (`ha-config-section-network`), drawn the way the
/// app's settings are: the addresses the server is reached at, its network adapters with their
/// addresses and which of them it uses, and the browsers of what it discovers on the network. It
/// only shows them: they are changed on the server.
public struct DashboardNetworkPage<Host: DashboardPanelsHost>: View {
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @ObservedObject private var host: Host
    @State private var state = DashboardSystemLoadState<NetworkInfo>.loading

    public init(host: Host) {
        self.host = host
    }

    private var strings: DashboardSystemStrings {
        panelStrings.system
    }

    public var body: some View {
        Group {
            switch state {
            case let .loaded(network):
                list(network)
            case .loading:
                DashboardSystemLoadingView(failure: nil)
            case let .failed(message):
                DashboardSystemLoadingView(failure: .some(message))
            }
        }
        .navigationTitle(strings.networkTitle)
        .navigationBarTitleDisplayMode(.large)
        .task {
            await load()
        }
    }

    private func list(_ network: NetworkInfo) -> some View {
        HAInsetList {
            Section(strings.networkURLTitle) {
                LabeledContent(strings.networkExternalURL, value: network.externalURL ?? network.cloudURL ?? "—")
                LabeledContent(strings.networkInternalURL, value: network.internalURL ?? strings.networkAutomatic)
            }
            if !network.adapters.isEmpty {
                Section {
                    LabeledContent(strings.networkAutoConfigure) {
                        Image(systemSymbol: network.isAutoConfigured ? .checkmark : .minus)
                    }
                    ForEach(network.adapters) { adapter in
                        adapterRow(adapter, isUsed: network.isUsed(adapter))
                    }
                } header: {
                    Text(strings.networkAdapter)
                } footer: {
                    Text(strings.networkAdapterInfo)
                }
            }
            Section {
                discoveryRow("/config/dhcp", strings.networkDHCP, strings.networkDHCPInfo)
                discoveryRow("/config/ssdp", strings.networkSSDP, strings.networkSSDPInfo)
                discoveryRow("/config/zeroconf", strings.networkZeroconf, strings.networkZeroconfInfo)
            } header: {
                Text(strings.networkDiscoveryTitle)
            } footer: {
                Text(strings.networkDiscoveryDescription)
            }
        }
        .refreshable {
            await load()
        }
    }

    private func adapterRow(_ adapter: NetworkAdapter, isUsed: Bool) -> some View {
        HStack(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    Text(adapter.name)
                    if adapter.isDefault {
                        Text(strings.networkDetected)
                            .haFont(.caption)
                            .haTextStyle(.secondary)
                    }
                }
                ForEach(adapter.addresses, id: \.self) { address in
                    Text(address)
                        .haFont(.footnote.monospacedDigit())
                        .haTextStyle(.secondary)
                        .textSelection(.enabled)
                }
            }
            Spacer(minLength: 8)
            if isUsed {
                Image(systemSymbol: .checkmark)
                    .foregroundStyle(Color.accentColor)
            }
        }
    }

    private func discoveryRow(_ path: String, _ title: String, _ description: String) -> some View {
        DashboardConfigNavigationRow(
            path: path,
            title: title,
            description: description,
            onUnavailable: { host.presentUnavailable(title) }
        )
    }

    private func load() async {
        async let network = host.system(.network)
        async let urls = host.system(.networkURLs)
        let (networkResult, urlsResult) = await (network, urls)
        if case let .failure(error) = urlsResult, state.value == nil {
            state = .failed(error.message)
            return
        }
        state = .loaded(NetworkInfo(network: try? networkResult.get(), urls: try? urlsResult.get()))
    }
}

#Preview {
    NavigationStack {
        DashboardNetworkPage(host: DashboardPanelsPreviewHost())
    }
}
