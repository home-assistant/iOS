import HADashboardPanelsKit
import Shared
import SwiftUI

/// The dialog with what MQTT knows of a device (`dialog-mqtt-device-debug-info`), in a sheet with
/// a navigation stack of its own: for each entity, the topic it was discovered on and its
/// discovery payload, then the last messages it received and sent by topic; for each trigger, its
/// discovery. A switch formats the messages' payloads as JSON where they are JSON.
///
/// The frontend's second switch shows the payloads as YAML; here they are shown as JSON only.
struct MQTTDeviceDebugInfoSheet<Host: DashboardIntegrationsHost>: View {
    @ObservedObject private var host: Host
    private let deviceId: String
    @State private var state = DashboardSystemLoadState<MQTTDeviceDebugInfo>.loading
    @State private var deserializes = true

    init(host: Host, deviceId: String) {
        self.host = host
        self.deviceId = deviceId
    }

    var body: some View {
        Group {
            switch state {
            case .loading:
                DashboardSystemLoadingView(failure: nil)
            case let .failed(message):
                DashboardSystemLoadingView(failure: .some(message))
            case let .loaded(info):
                IntegrationPageScroll {
                    IntegrationSectionHeader(FrontendStrings.uiDialogsMqttDeviceDebugInfoPayloadDisplay)
                    HASwitchField(label: FrontendStrings.uiDialogsMqttDeviceDebugInfoDeserialize, isOn: $deserializes)
                    IntegrationSectionHeader(FrontendStrings.uiDialogsMqttDeviceDebugInfoEntities)
                    if info.entities.isEmpty {
                        Text(FrontendStrings.uiDialogsMqttDeviceDebugInfoNoEntityDebugInfo)
                            .foregroundStyle(.secondary)
                    }
                    ForEach(info.entities) { entity in
                        Text(entity.entityId)
                            .haFont(.system(size: 16, weight: .medium))
                        if let discovery = entity.discovery {
                            self.discovery(discovery)
                        }
                        ForEach(entity.subscriptions) { topic in
                            messages(
                                topic,
                                title: FrontendStrings.format(
                                    FrontendStrings.uiDialogsMqttDeviceDebugInfoRecentMessages,
                                    ["n": topic.messages.count]
                                )
                            )
                        }
                        ForEach(entity.transmitted) { topic in
                            messages(
                                topic,
                                title: FrontendStrings.format(
                                    FrontendStrings.uiDialogsMqttDeviceDebugInfoRecentTxMessages,
                                    ["n": topic.messages.count]
                                )
                            )
                        }
                    }
                    IntegrationSectionHeader(FrontendStrings.uiDialogsMqttDeviceDebugInfoTriggers)
                    if info.triggers.isEmpty {
                        Text(FrontendStrings.uiDialogsMqttDeviceDebugInfoNoTriggerDebugInfo)
                            .foregroundStyle(.secondary)
                    }
                    ForEach(Array(info.triggers.enumerated()), id: \.offset) { _, trigger in
                        discovery(trigger)
                    }
                }
            }
        }
        .navigationTitle(FrontendStrings.format(
            FrontendStrings.uiDialogsMqttDeviceDebugInfoTitle,
            ["device": host.context.hass.devices[deviceId]?.displayName ?? ""]
        ))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                CloseButton()
            }
        }
        .task {
            switch await host.integrations(.mqtt(.deviceDebugInfo(deviceId: deviceId))) {
            case let .success(value):
                state = .loaded(MQTTDeviceDebugInfo(value: value))
            case let .failure(failure):
                state = .failed(failure.message)
            }
        }
    }

    @ViewBuilder
    private func discovery(_ discovery: MQTTDeviceDebugInfo.Discovery) -> some View {
        HACodeText(discovery.topic)
        if !discovery.payload.isEmpty {
            HACodeText(discovery.payload)
        }
    }

    @ViewBuilder
    private func messages(_ topic: MQTTDeviceDebugInfo.Topic, title: String) -> some View {
        Text("\(topic.topic) · \(title)")
            .haFont(.system(size: 14))
            .foregroundStyle(.secondary)
        ForEach(Array(topic.messages.enumerated()), id: \.offset) { _, message in
            HACodeText(
                [message.time, deserializes ? message.formattedPayload : message.payload].compactMap { $0 }
                    .joined(separator: "\n")
            )
        }
    }
}

#Preview {
    NavigationStack {
        MQTTDeviceDebugInfoSheet(host: DashboardIntegrationsPreviewFixtures.host(), deviceId: "mqtt-1")
    }
}
