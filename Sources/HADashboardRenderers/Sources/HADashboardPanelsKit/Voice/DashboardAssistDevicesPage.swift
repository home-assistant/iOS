import HADashboardUIKit
import SwiftUI

/// The devices that run Assist (`ha-config-voice-assistants-assist-devices`): each with the
/// assistant it uses and the area it is in; a row opens the device's page.
public struct DashboardAssistDevicesPage<Host: DashboardVoiceHost>: View {
    @Environment(\.dashboardVoiceStrings) private var strings
    @ObservedObject private var host: Host
    @State private var devices: [AssistDevice]?
    @State private var pipelines = VoiceAssistPipelines()
    @State private var failure: String??

    public init(host: Host) {
        self.host = host
    }

    public var body: some View {
        Group {
            if let devices {
                ScrollView {
                    VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
                        if devices.isEmpty {
                            HAEmptyStateView(icon: .devicesIcon, heading: strings.devicesTitle)
                        } else {
                            HAGroupedList {
                                ForEach(devices) { device in
                                    DashboardVoiceLink(
                                        host: host,
                                        address: "/config/devices/device/\(device.deviceId)"
                                    ) {
                                        DashboardVoiceRowLabel(
                                            headline: name(of: device),
                                            supportingText: details(of: device)
                                        )
                                        .haThemedText()
                                        .background(Color.haCardBackground)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                    }
                    .padding(DesignSystem.Spaces.two)
                }
            } else {
                DashboardSystemLoadingView(failure: failure)
            }
        }
        .navigationTitle(strings.devicesTitle)
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await load()
        }
    }

    private func name(of device: AssistDevice) -> String {
        let entry = host.context.hass.devices[device.deviceId]
        return entry?.nameByUser ?? entry?.name ?? device.deviceId
    }

    /// The assistant the device uses, then its area.
    private func details(of device: AssistDevice) -> String? {
        let context = host.context
        let selected = device.pipelineEntity.flatMap { context.states.state($0) }
        let pipeline = device.pipeline(selected: selected, in: pipelines)
        let assistant = pipeline.isPreferred
            ? strings.preferredAssistant(pipeline.name ?? "")
            : pipeline.name
        let areaId = context.hass.devices[device.deviceId]?.areaId
        let area = context.hass.areas.first { $0.areaId == areaId }?.name
        let parts = [assistant, area].compactMap { $0 }.filter { !$0.isEmpty }
        return parts.isEmpty ? nil : parts.joined(separator: " · ")
    }

    private func load() async {
        pipelines = await host.voice(.pipelines, VoiceAssistPipelines.init(value:)) ?? pipelines
        switch await host.voice(.assistDevices) {
        case let .success(value):
            devices = AssistDevice.list(from: value)
        case let .failure(error):
            if devices == nil {
                failure = .some(error.message)
            }
        }
    }
}

#Preview {
    NavigationStack {
        DashboardAssistDevicesPage(host: DashboardVoicePreviewHost())
    }
    .environmentObject(DashboardVoicePreviewFixtures.context)
}
