import HADashboardPanelsKit
import Shared
import SwiftUI

/// The page that adds Zigbee devices (`zha-add-devices-page`): it opens the network for joining
/// for 254 seconds, over a subscription that is closed with the page or when the time is up, and
/// lists the devices that join as their setup goes on. Once the search is over a button starts
/// it again. The bar's button shows the integration's log of the search.
///
/// Opening the network is what the page is for, so it does not ask first; it is opened once per
/// search and never again by itself.
struct ZHAAddDevicesPage<Host: DashboardIntegrationsHost>: View {
    @ObservedObject private var host: Host
    /// The device to add through; `nil` for the whole network.
    private let viaIEEE: String?
    /// Counts the searches, so "Try again" starts a new one.
    @State private var search = 0
    @State private var isActive = true
    @State private var devices: [ZHADevice] = []
    @State private var log = ""
    @State private var showsLog = false

    init(host: Host, viaIEEE: String? = nil) {
        self.host = host
        self.viaIEEE = viaIEEE
    }

    var body: some View {
        IntegrationPageScroll {
            VStack(spacing: DesignSystem.Spaces.two) {
                if isActive {
                    Text(FrontendStrings.uiPanelConfigZhaAddDevicePageSpinner)
                        .haFont(.system(size: 20, weight: .medium))
                        .multilineTextAlignment(.center)
                    HAProgressBar(label: FrontendStrings.uiPanelConfigZhaAddDevicePageSpinner)
                } else {
                    Button(FrontendStrings.uiPanelConfigZhaAddDevicePageSearchAgain) {
                        search += 1
                    }
                    .buttonStyle(.haCompact(appearance: .plain))
                }
            }
            .frame(maxWidth: .infinity)
            if devices.isEmpty {
                VStack(spacing: DesignSystem.Spaces.one) {
                    Text(FrontendStrings.format(
                        FrontendStrings.uiPanelConfigZhaAddDevicePagePairingMode,
                        ["documentation_link": FrontendStrings.uiPanelConfigZhaAddDevicePagePairingModeLink]
                    ))
                    Text(
                        isActive ? FrontendStrings.uiPanelConfigZhaAddDevicePageDiscoveredText : FrontendStrings
                            .uiPanelConfigZhaAddDevicePageNoDevicesFound
                    )
                }
                .haFont(.system(size: 14))
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
            }
            ForEach(devices) { device in
                ZHAPairingStatusCard(device: device) {
                    host.presentUnavailable(device.displayName)
                }
            }
            if showsLog {
                HACodeText(log)
            }
        }
        .navigationTitle(FrontendStrings.uiPanelConfigZhaAddDevice)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                // The frontend's own words, which it does not translate.
                Button(showsLog ? "Hide logs" : "Show logs") {
                    showsLog.toggle()
                }
            }
        }
        .task(id: search) {
            await run()
        }
    }

    /// One search: the network is open until the time is up, the server closes the subscription,
    /// or the page is left.
    private func run() async {
        isActive = true
        let events = host.integrationsEvents(.zha(.permitJoin(
            duration: ZHAServerSubscription.permitDuration,
            ieee: viaIEEE
        )))
        await withTaskGroup(of: Void.self) { group in
            group.addTask { @MainActor in
                for await message in events {
                    handle(ZHAPermitEvent(value: message))
                }
            }
            group.addTask {
                try? await Task.sleep(for: .seconds(ZHAServerSubscription.permitDuration))
            }
            await group.next()
            group.cancelAll()
        }
        if !Task.isCancelled {
            isActive = false
        }
    }

    private func handle(_ event: ZHAPermitEvent) {
        switch event {
        case let .log(line):
            log += line + "\n"
        case let .device(device):
            if let known = devices.firstIndex(where: { $0.ieee == device.ieee }) {
                devices[known] = device
            } else {
                devices.append(device)
            }
        case .unknown:
            break
        }
    }
}

#Preview {
    let host = DashboardIntegrationsPreviewFixtures.host()
    return NavigationStack {
        ZHAAddDevicesPage(host: host)
    }
    .environmentObject(host.context)
}
