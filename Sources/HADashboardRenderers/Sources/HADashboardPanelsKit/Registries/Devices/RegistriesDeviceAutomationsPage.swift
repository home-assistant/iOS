import HADashboardUIKit
import SwiftUI

/// What a device offers a new automation or script as its trigger, condition or action
/// (`device_automation/<kind>/list`), each called as its integration calls it. Choosing one goes to
/// the page that starts the automation or the script with the device in it; what was chosen is
/// not handed over, as the address has no place for it.
struct RegistriesDeviceAutomationsPage<Host: DashboardRegistriesHost>: View {
    @Environment(\.registriesStrings) private var strings
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject var host: Host
    let device: ConfigDevice
    let option: RegistriesDeviceAddTo
    /// Words of the server's the page is given rather than reads, for previews and tests.
    var words: [String: String] = [:]
    /// Told the address of the page to go to.
    var onSelect: (String) -> Void = { _ in }
    @State private var automations: [RegistriesDeviceAutomation]?
    @State private var hasFailed = false
    @State private var translations: [String: String] = [:]
    @State private var entityIds: [String: String] = [:]

    var body: some View {
        Group {
            if let automations, let kind = option.automationKind {
                HAInsetList {
                    Section {
                        if automations.isEmpty {
                            DashboardConfigEmptyRow(text: strings.devices.noAutomations(kind))
                        }
                        ForEach(automations) { automation in
                            Button {
                                onSelect(option.path(forDeviceId: device.id))
                            } label: {
                                DashboardConfigRow(
                                    title: name(of: automation, kind: kind),
                                    lines: [context.presenter.integrationName(automation.domain)]
                                ) {
                                    DashboardConfigIcon(icon: option.icon)
                                } trailing: {
                                    Image(systemSymbol: .plus)
                                        .haTextStyle(.tertiary)
                                }
                            }
                        }
                    }
                }
            } else if hasFailed {
                HAEmptyStateView(icon: .alertCircleOutlineIcon, description: strings.loadFailed) {}
            } else {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .navigationTitle(strings.devices.addToOption(option))
        .navigationBarTitleDisplayMode(.inline)
        .task(id: option) {
            await load()
        }
    }

    private func name(of automation: RegistriesDeviceAutomation, kind: RegistriesDeviceAutomationKind) -> String {
        automation.name(
            kind: kind,
            translations: translations,
            entityName: automation.entityName(
                entityIdsByRegistryId: entityIds,
                unknown: strings.devices.unknownEntity
            ) { entityId in
                context.states.entity(entityId) == nil ? nil : context.entityName(entityId)
            }
        )
    }

    private func load() async {
        guard let kind = option.automationKind,
              case let .success(value) = await host.registries(.deviceAutomations(kind, deviceId: device.id)) else {
            hasFailed = automations == nil
            return
        }
        let read = RegistriesDeviceAutomation.list(from: value)
        if case let .success(entities) = await host.config(.entities) {
            entityIds = RegistriesDeviceAutomation.entityIdsByRegistryId(from: entities)
        }
        var found = context.presenter.wording.translations.merging(words) { _, given in given }
        let domains = RegistriesDeviceAutomation.domains(of: read)
        let request = DataEntryFlowServerRequest.translations(category: .deviceAutomation, integrations: domains)
        if !domains.isEmpty, case let .success(answer) = await host.dataEntryFlow(request) {
            for (key, word) in answer["resources"]?.objectValue ?? answer.objectValue ?? [:] {
                if let word = word.stringValue, found[key] == nil {
                    found[key] = word
                }
            }
        }
        translations = found
        hasFailed = false
        automations = read
    }
}

#Preview {
    let host = DashboardRegistriesPreviewHost()
    return NavigationStack {
        RegistriesDeviceAutomationsPage(
            host: host,
            device: ConfigDevice(id: "ceiling_light", name: "Ceiling light"),
            option: .automationAction,
            words: RegistriesPreviewFixtures.deviceAutomationWords
        )
    }
    .environmentObject(host.context)
}
