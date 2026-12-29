import HADashboardPanelsKit
import Shared
import SwiftUI

/// The dialog that configures a Zigbee device again (`dialog-zha-reconfigure-device`), in a sheet
/// with a navigation stack of its own: what it is for and the warning about battery-powered
/// devices, the button that starts it, then how it goes (it goes on when the sheet is left), how
/// it ended, the steps it went through, and on demand what each cluster answered to its binding
/// and to the reporting of its attributes.
struct ZHAReconfigureSheet<Host: DashboardIntegrationsHost>: View {
    @ObservedObject private var host: Host
    private let device: ZHADevice
    @State private var run = ZHAReconfiguration()
    /// Counts the starts: the subscription is followed for the current one.
    @State private var started = 0
    @State private var showsDetails = false

    init(host: Host, device: ZHADevice) {
        self.host = host
        self.device = device
    }

    var body: some View {
        IntegrationPageScroll {
            switch run.status {
            case nil:
                Text(FrontendStrings.uiDialogsZhaReconfigureDeviceIntroduction)
                Text(FrontendStrings.uiDialogsZhaReconfigureDeviceBatteryDeviceWarning)
                    .italic()
            case .started:
                HAProgressBar(label: FrontendStrings.uiDialogsZhaReconfigureDeviceInProgress)
                Text(FrontendStrings.uiDialogsZhaReconfigureDeviceInProgress)
                    .bold()
                Text(FrontendStrings.uiDialogsZhaReconfigureDeviceRunInBackground)
            case .failed:
                HAAlertView(FrontendStrings.uiDialogsZhaReconfigureDeviceConfigurationFailed, alertType: .error)
            case .finished:
                HAAlertView(FrontendStrings.uiDialogsZhaReconfigureDeviceConfigurationComplete, alertType: .success)
            }
            if !run.stages.isEmpty {
                HStack(spacing: DesignSystem.Spaces.two) {
                    ForEach(run.stages, id: \.self) { stage in
                        Label {
                            Text(stage.rawValue)
                        } icon: {
                            MaterialDesignIconsImage(icon: .checkCircleIcon, size: 20)
                                .foregroundStyle(Color.haSuccessColor)
                        }
                    }
                }
                .haFont(.system(size: 14))
            }
            if showsDetails {
                ForEach(run.clusters) { cluster in
                    details(cluster)
                }
            }
        }
        .dashboardBottomButtons {
            Group {
                if run.status == nil {
                    Button {
                        Task {
                            await start()
                        }
                    } label: {
                        Text(FrontendStrings.uiDialogsZhaReconfigureDeviceStartReconfiguration)
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.primaryButton)
                } else {
                    Button {
                        showsDetails.toggle()
                    } label: {
                        Text(
                            showsDetails ? FrontendStrings.uiDialogsZhaReconfigureDeviceButtonHide : FrontendStrings
                                .uiDialogsZhaReconfigureDeviceButtonShow
                        )
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.secondaryButton)
                }
            }
        }
        .navigationTitle("\(FrontendStrings.uiDialogsZhaReconfigureDeviceHeading): \(device.displayName)")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                CloseButton()
            }
        }
        .task(id: started) {
            guard started > 0 else {
                return
            }
            for await message in host.integrationsEvents(.zha(.reconfigure(ieee: device.ieee))) {
                // Done: the subscription is closed, as the frontend closes it.
                guard !run.handle(message) else {
                    break
                }
            }
        }
    }

    private func details(_ cluster: ZHAReconfiguration.ClusterStatus) -> some View {
        HAGroupedList(header: "\(FrontendStrings.uiDialogsZhaReconfigureDeviceClusterHeader): \(cluster.cluster.name)") {
            HAListItemValue(label: FrontendStrings.uiDialogsZhaReconfigureDeviceBindHeader) {
                if let success = cluster.bindSuccess {
                    result(success)
                }
            }
            ForEach(cluster.attributes) { attribute in
                HAListItemValue(label: "\(FrontendStrings.uiDialogsZhaReconfigureDeviceAttribute): \(attribute.name)") {
                    HStack(spacing: DesignSystem.Spaces.one) {
                        if !attribute.isSuccess {
                            Text(attribute.status)
                        }
                        Text(
                            [attribute.min, attribute.max, attribute.change]
                                .map { $0.map { HANumberInput.text(of: $0) } ?? "" }.joined(separator: "/")
                        )
                        result(attribute.isSuccess)
                    }
                    .accessibilityLabel(FrontendStrings.uiDialogsZhaReconfigureDeviceMinMaxChange)
                }
            }
        }
    }

    private func result(_ success: Bool) -> some View {
        MaterialDesignIconsImage(icon: success ? .checkCircleIcon : .closeCircleIcon, size: 20)
            .foregroundStyle(success ? Color.haSuccessColor : Color.haErrorColor)
    }

    /// As the frontend: the device's clusters are read first, then the subscription is opened,
    /// which is what starts the reconfiguration.
    private func start() async {
        var clusters: [ZHACluster] = []
        if case let .success(value) = await host.integrations(.zha(.clusters(ieee: device.ieee))) {
            clusters = (value.arrayValue ?? []).compactMap(ZHACluster.init(value:))
        }
        run.start(clusters: clusters)
        started += 1
    }
}

#Preview {
    NavigationStack {
        ZHAReconfigureSheet(
            host: DashboardIntegrationsPreviewFixtures.host(),
            device: ZHADevice(ieee: DashboardZHAPreviewFixtures.bulbIEEE, name: "Desk lamp")
        )
    }
}
