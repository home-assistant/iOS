import HADashboardPanelsKit
import SwiftUI

/// The network information page of the Zigbee panel (`zha-network-info-page`): the channel with
/// the button that changes it, the network's ids, the coordinator, and the adapter. Changing the
/// channel opens the frontend's dialog as a sheet; on an adapter shared with Thread through the
/// multiprotocol app it says where the channel is changed instead.
struct ZHANetworkInfoPage<Host: DashboardIntegrationsHost>: View {
    @Environment(\.dashboardIntegrationsStrings) private var integrationsStrings
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @ObservedObject private var host: Host
    @State private var state = DashboardSystemLoadState<ZHANetworkSettings>.loading
    @State private var isChangingChannel = false
    @State private var notice: ZHANotice?

    init(host: Host) {
        self.host = host
    }

    private var strings: DashboardZHAStrings {
        integrationsStrings.zha
    }

    var body: some View {
        Group {
            switch state {
            case .loading:
                DashboardSystemLoadingView(failure: nil)
            case let .failed(message):
                DashboardSystemLoadingView(failure: .some(message))
            case let .loaded(settings):
                IntegrationPageScroll {
                    HAGroupedList {
                        HAListItemButton(
                            label: strings.configurationPageChannelLabel,
                            value: settings.channel.map(String.init) ?? "",
                            endIcon: .pencilIcon
                        ) {
                            changeChannel(settings)
                        }
                        .accessibilityHint(strings.configurationPageChangeChannel)
                        fact("PAN ID", settings.panId)
                        fact("Extended PAN ID", settings.extendedPanId)
                        fact("Coordinator IEEE", settings.coordinatorIEEE)
                        fact(strings.configurationPageRadioType, settings.radioType)
                        fact(strings.configurationPageSerialPort, settings.devicePath)
                        if settings.showsBaudrate {
                            fact(strings.configurationPageBaudrate, settings.baudrate.map(String.init))
                        }
                    }
                }
                .refreshable {
                    await load()
                }
            }
        }
        .navigationTitle(strings.configurationPageNetworkInfoTitle)
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $isChangingChannel) {
            NavigationStack {
                ZHAChangeChannelSheet(host: host) {
                    Task {
                        await load()
                    }
                }
            }
            .modifier(host.surroundings())
        }
        .alert(notice?.title ?? "", isPresented: Binding(get: { notice != nil }, set: {
            if !$0 {
                notice = nil
            }
        }), presenting: notice) { _ in
            Button(panelStrings.okLabel, role: .cancel) {}
        } message: { notice in
            Text(notice.text)
        }
        .task {
            await load()
        }
    }

    private func fact(_ label: String, _ value: String?) -> some View {
        HAListItemValue(label: label, value: value ?? "")
    }

    private func changeChannel(_ settings: ZHANetworkSettings) {
        if settings.isMultiprotocol {
            notice = ZHANotice(
                title: strings.configurationPageChannelDialogTitle,
                text: strings.configurationPageChannelDialogText
            )
        } else {
            isChangingChannel = true
        }
    }

    private func load() async {
        switch await host.integrations(.zha(.networkSettings)) {
        case let .success(value):
            state = .loaded(ZHANetworkSettings(value: value))
        case let .failure(failure):
            if state.value == nil {
                state = .failed(failure.message)
            }
        }
    }
}

#Preview {
    NavigationStack {
        ZHANetworkInfoPage(host: DashboardIntegrationsPreviewFixtures.host())
    }
}
