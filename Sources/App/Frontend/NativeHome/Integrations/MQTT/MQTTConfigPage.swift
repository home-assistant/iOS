import HADashboardPanelsKit
import Shared
import SwiftUI

/// The MQTT panel (`mqtt-config-panel`), under the system's bar: whether the integration is
/// loaded and how many devices it has, "My network" with its devices and entities and the way to
/// its map, the integration's options and its connection settings, the tool that publishes a
/// packet (topic, QoS, retain, and a payload that may be a template), and the tool that listens
/// to a topic (`mqtt-subscribe-card`: the messages as they come, newest first, thirty kept, their
/// JSON formatted on demand). Without an entry it offers to set MQTT up.
///
/// The connection settings are a reconfigure flow, which the flows' page does not start yet: the
/// row says the page has no native version of it.
struct MQTTConfigPage<Host: DashboardIntegrationsHost>: View {
    /// A message heard, with when and which it was.
    private struct Heard: Identifiable {
        let id: Int
        let message: MQTTMessage
        let time: Date
    }

    @Environment(\.dashboardPanelStrings) private var panelStrings
    @Environment(\.dashboardPanelNow) private var now
    @ObservedObject private var host: Host
    @State private var entry: DashboardSystemLoadState<ConfigEntry?> = .loading
    @State private var registryDevices: [ConfigDevice] = []
    @State private var topic = ""
    @State private var payload = ""
    @State private var qos = 0
    @State private var retain = false
    @State private var listenTopic = ""
    @State private var listenQoS = 0
    @State private var formatsJSON = false
    /// Counts the times listening was started; `nil` while not listening.
    @State private var listening: Int?
    @State private var listens = 0
    @State private var heard: [Heard] = []
    @State private var heardCount = 0
    @State private var flow: DataEntryFlowStart?
    @State private var error: String?

    init(host: Host) {
        self.host = host
    }

    var body: some View {
        Group {
            switch entry {
            case .loading:
                DashboardSystemLoadingView(failure: nil)
            case let .failed(message):
                DashboardSystemLoadingView(failure: .some(message))
            case let .loaded(entry):
                if let entry {
                    content(entry)
                } else {
                    HAEmptyStateView(
                        icon: .alertCircleOutlineIcon,
                        heading: FrontendStrings.uiPanelConfigMqttNotConfiguredTitle,
                        description: FrontendStrings.uiPanelConfigMqttNotConfiguredDescription
                    ) {
                        Button(FrontendStrings.uiPanelConfigMqttSetUp) {
                            flow = .config(handler: "mqtt")
                        }
                        .buttonStyle(.haCompact(appearance: .plain))
                    }
                }
            }
        }
        .navigationTitle(FrontendStrings.uiPanelConfigMqttTitle)
        .navigationBarTitleDisplayMode(.large)
        .dashboardDataEntryFlow(host: host, start: $flow) { _ in
            Task {
                await load()
            }
        }
        .integrationError($error)
        .task {
            await load()
        }
        .task(id: listening) {
            guard listening != nil else {
                return
            }
            for await value in host.integrationsEvents(.mqtt(.topic(listenTopic, qos: listenQoS))) {
                heardCount += 1
                heard = [Heard(id: heardCount - 1, message: MQTTMessage(value: value), time: now ?? Date())]
                    + heard.prefix(29)
            }
            // Closed by the server: no longer listening.
            if !Task.isCancelled {
                listening = nil
            }
        }
    }

    private func content(_ entry: ConfigEntry) -> some View {
        let deviceIds = Set(registryDevices.filter { $0.configEntries.contains(entry.entryId) }.map(\.id))
        let entityCount = host.context.hass.entities.values.filter { $0.deviceId.map(deviceIds.contains) ?? false }
            .count
        let isOnline = entry.state == .loaded
        return IntegrationPageScroll {
            HAGroupedList {
                HStack(spacing: DesignSystem.Spaces.two) {
                    MaterialDesignIconsImage(icon: isOnline ? .checkIcon : .alertCircleOutlineIcon, size: 24)
                        .foregroundStyle(isOnline ? Color.haSuccessColor : Color.haErrorColor)
                        .frame(width: 40, height: 40)
                        .background((isOnline ? Color.haSuccessColor : Color.haErrorColor).opacity(0.2), in: Circle())
                    VStack(alignment: .leading, spacing: 2) {
                        Text(
                            isOnline ? FrontendStrings.uiPanelConfigMqttStatusOnline : FrontendStrings
                                .uiPanelConfigMqttStatusOffline
                        )
                        .haFont(.system(size: 20, weight: .medium))
                        Text(FrontendStrings.format(
                            FrontendStrings.uiPanelConfigMqttDevices,
                            ["count": deviceIds.count]
                        ))
                        .haFont(.system(size: 14))
                        .foregroundStyle(.secondary)
                    }
                    Spacer(minLength: DesignSystem.Spaces.one)
                    DashboardIntegrationIcon(domain: "mqtt", size: 40)
                }
                .padding(DesignSystem.Spaces.two)
                .frame(maxWidth: .infinity, alignment: .leading)
                .haThemedText()
                .background(Color.haCardBackground)
                .accessibilityElement(children: .combine)
            }
            HAGroupedList(header: FrontendStrings.uiPanelConfigMqttMyNetworkTitle) {
                link(
                    "/config/devices/dashboard?historyBack=1&config_entry=\(entry.entryId)&status=disabled",
                    FrontendStrings.format(FrontendStrings.uiPanelConfigMqttDeviceCount, ["count": deviceIds.count]),
                    icon: .devicesIcon
                )
                link(
                    "/config/entities?historyBack=1&config_entry=\(entry.entryId)",
                    FrontendStrings.format(FrontendStrings.uiPanelConfigMqttEntityCount, ["count": entityCount]),
                    icon: .shapeIcon
                )
                link(
                    MQTTRoute.visualization.address,
                    FrontendStrings.uiPanelConfigMqttShowMap,
                    icon: .vectorPolylineIcon
                )
            }
            HAGroupedList {
                HAListItemButton(
                    headline: FrontendStrings.uiPanelConfigMqttOptionFlow,
                    supportingText: FrontendStrings.uiPanelConfigMqttOptionFlowDescription,
                    icon: .tuneIcon
                ) {
                    flow = .options(entryId: entry.entryId, domain: entry.domain)
                }
                HAListItemButton(
                    headline: FrontendStrings.uiPanelConfigMqttConfigFlow,
                    supportingText: FrontendStrings.uiPanelConfigMqttConfigFlowDescription,
                    icon: .cogIcon
                ) {
                    // A reconfigure flow: no native version yet.
                    host.presentUnavailable(FrontendStrings.uiPanelConfigMqttConfigFlow)
                }
            }
            publishTool
            listenTool
        }
        .refreshable {
            await load()
        }
    }

    @ViewBuilder
    private var publishTool: some View {
        IntegrationSectionHeader(FrontendStrings.uiPanelConfigMqttDescriptionPublish)
        HAInput(label: FrontendStrings.uiPanelConfigMqttTopic, text: $topic, keepsCase: true)
        HASelect(
            label: FrontendStrings.uiPanelConfigMqttQos,
            options: MQTTServerSubscription.qosLevels.map { HASelectOption(id: $0, title: String($0)) },
            selection: $qos
        )
        HASwitchField(label: FrontendStrings.uiPanelConfigMqttRetain, isOn: $retain)
        HATextArea(label: FrontendStrings.uiPanelConfigMqttPayload, text: $payload)
        HStack {
            Spacer(minLength: .zero)
            Button(FrontendStrings.uiPanelConfigMqttPublish) {
                Task {
                    let request = MQTTServerRequest.publish(topic: topic, payload: payload, qos: qos, retain: retain)
                    if case let .failure(failure) = await host.integrations(.mqtt(request)) {
                        error = failure.message ?? panelStrings.errorLabel
                    }
                }
            }
            .buttonStyle(.haCompact(appearance: .plain))
        }
    }

    @ViewBuilder
    private var listenTool: some View {
        let isListening = listening != nil
        IntegrationSectionHeader(FrontendStrings.uiPanelConfigMqttDescriptionListen)
        HASwitchField(label: FrontendStrings.uiPanelConfigMqttJsonFormatting, isOn: $formatsJSON)
        HAInput(
            label: isListening ? FrontendStrings.uiPanelConfigMqttListeningTo : FrontendStrings
                .uiPanelConfigMqttSubscribeTo,
            text: $listenTopic,
            keepsCase: true,
            isDisabled: isListening
        )
        HASelect(
            label: FrontendStrings.uiPanelConfigMqttQos,
            options: MQTTServerSubscription.qosLevels.map { HASelectOption(id: $0, title: String($0)) },
            selection: $listenQoS
        )
        .disabled(isListening)
        HStack {
            Spacer(minLength: .zero)
            Button(
                isListening ? FrontendStrings.uiPanelConfigMqttStopListening : FrontendStrings
                    .uiPanelConfigMqttStartListening
            ) {
                if isListening {
                    listening = nil
                } else {
                    listens += 1
                    listening = listens
                }
            }
            .buttonStyle(.haCompact(appearance: .plain))
            .disabled(listenTopic.isEmpty)
        }
        ForEach(heard) { heard in
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.half) {
                Text(FrontendStrings.format(
                    FrontendStrings.uiPanelConfigMqttMessageReceived,
                    [
                        "id": String(heard.id),
                        "topic": heard.message.topic,
                        "time": host.context.presenter.timeWithSecondsText(heard.time),
                    ]
                ))
                .haFont(.system(size: 14))
                HACodeText(formatsJSON ? heard.message.formattedPayload : heard.message.payload)
                Text("QoS: \(heard.message.qos) - Retain: \(heard.message.retain ? "true" : "false")")
                    .haFont(.system(size: 12))
                    .foregroundStyle(.secondary)
            }
            .textSelection(.enabled)
        }
    }

    private func link(_ path: String, _ headline: String, icon: MaterialDesignIcons) -> some View {
        IntegrationLinkRow(path: path, headline: headline, icon: icon) {
            host.presentUnavailable(headline)
        }
    }

    private func load() async {
        switch await host.integrations(.common(.configEntries(domain: "mqtt"))) {
        case let .success(value):
            entry = .loaded(ConfigEntry.list(from: value).first { !$0.isDisabled && !$0.isIgnored })
        case let .failure(failure):
            if entry.value == nil {
                entry = .failed(failure.message)
            }
            return
        }
        if case let .success(value) = await host.config(.devices) {
            registryDevices = ConfigDevice.list(from: value)
        }
    }
}

#Preview {
    let host = DashboardIntegrationsPreviewFixtures.host()
    return NavigationStack {
        MQTTConfigPage(host: host)
    }
    .integrationsDestination(host: host)
    .environmentObject(host.context)
}
