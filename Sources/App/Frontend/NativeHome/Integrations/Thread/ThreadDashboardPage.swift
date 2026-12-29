import HADashboardPanelsKit
import Shared
import SwiftUI

/// The Thread panel (`thread-config-panel`): the preferred network ("My network") and the others,
/// each with the border routers found on it over the discovery's subscription and the way to its
/// information. A router's menu makes it the network's default; one that is an Open Thread Border
/// Router of this server can also be reset, moved to another channel, and added to the preferred
/// network, each after the frontend's own question. A network that is not preferred can be made
/// so, and its credentials deleted once no router is found on it, after asking. The bar's menu
/// adds credentials from their TLV and adds a border router through its config flow.
///
/// Keeping the credentials in the phone's keychain and importing them from it
/// (`thread/store_in_platform_keychain`, `thread/import_credentials`) are messages to the app, not
/// to the server: those rows say the page has no native version of them.
struct ThreadDashboardPage<Host: DashboardIntegrationsHost>: View {
    private enum Prompt: String, Identifiable {
        case addDataset
        case changeChannel

        var id: String { rawValue }
    }

    @Environment(\.dashboardIntegrationsStrings) private var integrationsStrings
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @Environment(\.locale) private var locale
    @Environment(\.openURL) private var openURL
    @ObservedObject private var host: Host
    private let configEntryId: String?
    @State private var datasets: DashboardSystemLoadState<[ThreadDataset]> = .loading
    @State private var discovery = ThreadRouterDiscovery()
    @State private var otbr: [String: OTBRInfo]?
    @State private var prompt: Prompt?
    @State private var text = ""
    @State private var channelRouter: OTBRInfo?
    @State private var confirmation: IntegrationConfirmation?
    @State private var notice: (title: String, text: String)?
    @State private var addRouter: DataEntryFlowStart?

    init(host: Host, configEntryId: String? = nil) {
        self.host = host
        self.configEntryId = configEntryId
    }

    var body: some View {
        Group {
            switch datasets {
            case .loading:
                DashboardSystemLoadingView(failure: nil)
            case let .failed(message):
                DashboardSystemLoadingView(failure: .some(message))
            case let .loaded(datasets):
                content(ThreadNetwork.group(routers: discovery.routers, datasets: datasets, locale: locale))
            }
        }
        .navigationTitle("Thread")
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Button(FrontendStrings.uiPanelConfigThreadAddDatasetFromTlv) {
                        text = ""
                        prompt = .addDataset
                    }
                    Button(FrontendStrings.uiPanelConfigThreadAddOpenThreadBorderRouter) {
                        addRouter = .config(handler: "otbr")
                    }
                } label: {
                    Label(integrationsStrings.menu, systemSymbol: .ellipsisCircle)
                }
            }
        }
        .alert(
            prompt == .addDataset ? FrontendStrings.uiPanelConfigThreadAddDataset : FrontendStrings
                .uiPanelConfigThreadChangeChannel,
            isPresented: Binding(
                get: { prompt != nil },
                set: {
                    if !$0 {
                        prompt = nil
                    }
                }
            ),
            presenting: prompt
        ) { asked in
            TextField(
                asked == .addDataset ? FrontendStrings.uiPanelConfigThreadAddDatasetLabel : FrontendStrings
                    .uiPanelConfigThreadChangeChannelLabel,
                text: $text
            )
            .keyboardType(asked == .changeChannel ? .numberPad : .default)
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled()
            Button(
                asked == .addDataset ? FrontendStrings.uiPanelConfigThreadAddDatasetButton : FrontendStrings
                    .uiPanelConfigThreadChangeChannel
            ) {
                submit(asked)
            }
            Button(panelStrings.cancelLabel, role: .cancel) {}
        } message: { asked in
            if asked == .changeChannel {
                Text(FrontendStrings.uiPanelConfigThreadChangeChannelText)
            }
        }
        .alert(notice?.title ?? "", isPresented: Binding(get: { notice != nil }, set: {
            if !$0 {
                notice = nil
            }
        })) {
            Button(panelStrings.okLabel, role: .cancel) {}
        } message: {
            Text(notice?.text ?? "")
        }
        .integrationConfirmation($confirmation)
        .dashboardDataEntryFlow(host: host, start: $addRouter) { _ in
            Task {
                await load()
            }
        }
        .task {
            await load()
        }
        .task {
            for await message in host.integrationsEvents(.thread(.discoverRouters)) {
                discovery.process(message)
            }
        }
    }

    private func content(_ networks: (preferred: ThreadNetwork?, others: [ThreadNetwork])) -> some View {
        IntegrationPageScroll {
            IntegrationSectionHeader(FrontendStrings.uiPanelConfigThreadMyNetwork)
            if let preferred = networks.preferred {
                network(preferred)
            } else {
                HAGroupedList {
                    HAGroupedListNote(FrontendStrings.uiPanelConfigThreadNoPreferredNetwork)
                    if let url = URL(string: "https://www.home-assistant.io/integrations/thread") {
                        HAListItemButton(
                            headline: FrontendStrings.uiPanelConfigThreadMoreInfo,
                            endIcon: .openInNewIcon
                        ) {
                            openURL(url)
                        }
                    }
                }
            }
            if !networks.others.isEmpty {
                IntegrationSectionHeader(FrontendStrings.uiPanelConfigThreadOtherNetworks)
                ForEach(networks.others) { other in
                    network(other)
                }
            }
            HAGroupedList {
                HAListItemButton(
                    headline: FrontendStrings.uiPanelConfigThreadThreadNetworkSendCredentialsHa,
                    supportingText: FrontendStrings.uiPanelConfigThreadThreadNetworkSendCredentialsHaDescription,
                    endIcon: nil
                ) {
                    // A message to the app, not to the server.
                    host.presentUnavailable(FrontendStrings.uiPanelConfigThreadThreadNetworkSendCredentialsHa)
                }
            }
        }
        .refreshable {
            await load()
        }
    }

    @ViewBuilder
    private func network(_ network: ThreadNetwork) -> some View {
        let otbrOfNetwork = network.dataset.flatMap { OTBRInfo.find(in: otbr, for: $0) }
        HAGroupedList(header: network.name) {
            if network.routers.isEmpty {
                HAGroupedListNote(
                    otbrOfNetwork != nil ? FrontendStrings
                        .uiPanelConfigThreadNoRoutersOtbrNetwork : FrontendStrings.uiPanelConfigThreadNoBorderRouters
                )
                if let otbrOfNetwork {
                    HAListItemButton(headline: FrontendStrings.uiPanelConfigThreadResetBorderRouter, endIcon: nil) {
                        askReset(otbrOfNetwork)
                    }
                }
            } else {
                HAListItemValue(
                    label: FrontendStrings
                        .format(FrontendStrings.uiPanelConfigThreadBorderRouters, ["count": network.routers.count]),
                    value: ""
                )
            }
            ForEach(network.routers) { router in
                routerRow(router, in: network)
            }
            if let dataset = network.dataset {
                IntegrationLinkRow(
                    path: ThreadRoute.networkInfo(datasetId: dataset.datasetId, configEntryId: configEntryId).address,
                    headline: FrontendStrings.uiPanelConfigThreadNetworkInfoTitle,
                    supportingText: FrontendStrings.uiPanelConfigThreadNetworkInfoDescription,
                    icon: .informationOutlineIcon,
                    onUnavailable: { host.presentUnavailable(FrontendStrings.uiPanelConfigThreadNetworkInfoTitle) }
                )
                if !dataset.isPreferred {
                    HAListItemButton(
                        headline: FrontendStrings.uiPanelConfigThreadThreadNetworkMakePreferred,
                        endIcon: nil
                    ) {
                        perform(.setPreferredDataset(datasetId: dataset.datasetId))
                    }
                } else {
                    HAListItemButton(
                        headline: FrontendStrings.uiPanelConfigThreadThreadNetworkSendCredentialsPhone,
                        supportingText: FrontendStrings.uiPanelConfigThreadThreadNetworkSendCredentialsPhoneDescription,
                        endIcon: nil
                    ) {
                        // A message to the app, not to the server.
                        host.presentUnavailable(FrontendStrings.uiPanelConfigThreadThreadNetworkSendCredentialsPhone)
                    }
                }
                if network.canDeleteDataset {
                    HAListItemButton(
                        headline: FrontendStrings.uiPanelConfigThreadThreadNetworkDeleteCredentials,
                        icon: .deleteIcon,
                        endIcon: nil
                    ) {
                        askDelete(dataset, of: network)
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func routerRow(_ router: ThreadRouter, in network: ThreadNetwork) -> some View {
        let own = otbr?[router.extendedAddress]
        let isDefault = network.dataset.map { router.extendedAddress == $0.preferredExtendedAddress } ?? false
        let canBeDefault = network.dataset != nil
        HStack(spacing: DesignSystem.Spaces.one) {
            if let brand = router.brand {
                DashboardIntegrationIcon(domain: brand, size: 28)
            }
            HAListItemText(
                headline: router.displayName,
                supportingText: [
                    router.modelName,
                    own != nil ? FrontendStrings.uiPanelConfigThreadManagedByHomeAssistant : nil,
                    isDefault ? FrontendStrings.uiPanelConfigThreadDefaultRouter : nil,
                ].compactMap { $0 }.joined(separator: " · ")
            )
            .frame(maxWidth: .infinity, alignment: .leading)
            if canBeDefault || own != nil {
                Menu {
                    if let dataset = network.dataset {
                        Button(
                            isDefault ? FrontendStrings.uiPanelConfigThreadDefaultRouter : FrontendStrings
                                .uiPanelConfigThreadSetDefaultRouter
                        ) {
                            perform(.setPreferredBorderAgent(
                                datasetId: dataset.datasetId,
                                borderAgentId: router.borderAgentId,
                                extendedAddress: router.extendedAddress
                            ))
                        }
                        .disabled(isDefault)
                    }
                    if let own {
                        Button(FrontendStrings.uiPanelConfigThreadResetBorderRouter, role: .destructive) {
                            askReset(own)
                        }
                        Button(FrontendStrings.uiPanelConfigThreadChangeChannel) {
                            channelRouter = own
                            text = own.channel.map(String.init) ?? ""
                            prompt = .changeChannel
                        }
                        if network.dataset?.isPreferred != true {
                            Button(FrontendStrings.uiPanelConfigThreadAddToMyNetwork) {
                                askSetDataset(own)
                            }
                        }
                    }
                } label: {
                    Image(systemSymbol: .ellipsis)
                        .frame(width: 32, height: 32)
                        .accessibilityLabel(integrationsStrings.menu)
                }
            }
        }
        .padding(DesignSystem.Spaces.oneAndHalf)
        .haThemedText()
        .background(Color.haCardBackground)
    }

    private func askReset(_ router: OTBRInfo) {
        confirmation = IntegrationConfirmation(
            title: FrontendStrings.uiPanelConfigThreadConfirmResetBorderRouter,
            text: FrontendStrings.uiPanelConfigThreadConfirmResetBorderRouterText,
            confirm: panelStrings.okLabel
        ) {
            await configure(.otbrCreateNetwork(extendedAddress: router.extendedAddress))
        }
    }

    /// Puts a border router on the preferred network, which replaces the one it is on.
    private func askSetDataset(_ router: OTBRInfo) {
        guard let preferred = datasets.value?.first(where: \.isPreferred) else {
            return
        }
        confirmation = IntegrationConfirmation(
            title: FrontendStrings.uiPanelConfigThreadConfirmSetDatasetBorderRouter,
            text: FrontendStrings.uiPanelConfigThreadConfirmSetDatasetBorderRouterText,
            confirm: panelStrings.okLabel
        ) {
            await configure(.otbrSetNetwork(extendedAddress: router.extendedAddress, datasetId: preferred.datasetId))
        }
    }

    private func askDelete(_ dataset: ThreadDataset, of network: ThreadNetwork) {
        confirmation = IntegrationConfirmation(
            title: FrontendStrings.format(
                FrontendStrings.uiPanelConfigThreadConfirmDeleteDataset,
                ["name": network.name]
            ),
            text: FrontendStrings.uiPanelConfigThreadConfirmDeleteDatasetText,
            confirm: integrationsStrings.delete
        ) {
            await configure(.deleteDataset(datasetId: dataset.datasetId))
        }
    }

    private func submit(_ asked: Prompt) {
        let answer = text
        guard !answer.isEmpty else {
            return
        }
        switch asked {
        case .addDataset:
            perform(.addDatasetTLV(source: "manual", tlv: answer))
        case .changeChannel:
            guard let router = channelRouter else {
                return
            }
            guard let channel = OTBRInfo.channel(from: answer) else {
                notice = (
                    FrontendStrings.uiPanelConfigThreadChangeChannelInvalid,
                    FrontendStrings.uiPanelConfigThreadChangeChannelRange
                )
                return
            }
            Task {
                switch await host.integrations(.thread(.otbrSetChannel(
                    extendedAddress: router.extendedAddress,
                    channel: channel
                ))) {
                case let .success(value):
                    notice = (
                        FrontendStrings.uiPanelConfigThreadChangeChannelInitiatedTitle,
                        FrontendStrings.format(
                            FrontendStrings.uiPanelConfigThreadChangeChannelInitiatedText,
                            ["delay": OTBRInfo.channelChangeMinutes(from: value)]
                        )
                    )
                case let .failure(failure):
                    notice = (FrontendStrings.uiPanelConfigThreadOtbrConfigFailed, failure.message ?? "")
                }
                await load()
            }
        }
    }

    private func perform(_ request: ThreadServerRequest) {
        Task {
            await configure(request)
        }
    }

    private func configure(_ request: ThreadServerRequest) async {
        if case let .failure(failure) = await host.integrations(.thread(request)) {
            notice = (FrontendStrings.uiPanelConfigThreadOtbrConfigFailed, failure.message ?? "")
        }
        await load()
    }

    private func load() async {
        switch await host.integrations(.thread(.listDatasets)) {
        case let .success(value):
            datasets = .loaded(ThreadDataset.list(from: value))
        case let .failure(failure):
            if datasets.value == nil {
                datasets = .failed(failure.message)
            }
        }
        // Only where this server runs border routers of its own.
        if host.context.hass.components.contains("otbr"),
           case let .success(value) = await host.integrations(.thread(.otbrInfo)) {
            otbr = OTBRInfo.dictionary(from: value)
        } else {
            otbr = nil
        }
    }
}

#Preview {
    let host = DashboardIntegrationsPreviewFixtures.host()
    return NavigationStack {
        ThreadDashboardPage(host: host)
    }
    .integrationsDestination(host: host)
    .environmentObject(host.context)
}
