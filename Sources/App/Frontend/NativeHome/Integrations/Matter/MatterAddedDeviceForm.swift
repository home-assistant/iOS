import HADashboardPanelsKit
import Shared
import SwiftUI

/// What an added Matter device is called, where it is and what it is
/// (`matter-add-device-device-added`).
struct MatterAddedDeviceForm<Host: DashboardIntegrationsHost>: View {
    @Environment(\.registriesStrings) private var registriesStrings
    @ObservedObject var host: Host
    @ObservedObject var model: MatterAddDeviceModel

    var body: some View {
        HStack(spacing: DesignSystem.Spaces.oneAndHalf) {
            DashboardIntegrationIcon(domain: "matter", size: 40)
            VStack(alignment: .leading, spacing: 2) {
                Text(model.device?.nameByUser ?? model.device?.name ?? IntegrationProtocol.matter.name)
                Text(IntegrationProtocol.matter.name)
                    .haFont(.subheadline)
                    .haTextStyle(.secondary)
            }
        }
        .accessibilityElement(children: .combine)
        HAInput(label: FrontendStrings.uiPanelConfigIntegrationsConfigFlowDeviceName, text: $model.name)
        HASelect(
            label: FrontendStrings.uiComponentsAreaPickerArea,
            options: [HASelectOption(id: "", title: "—")]
                + host.context.hass.areas.map { HASelectOption(id: $0.areaId, title: $0.name) },
            selection: $model.areaId
        )
        let classes = model.deviceClasses
        if !classes.related.isEmpty {
            HASelect(
                label: FrontendStrings.uiDialogsEntityRegistryEditorDeviceClass,
                options: [HASelectOption(id: "", title: "—")] + options(classes.related) + options(classes.others),
                selection: $model.deviceClass
            )
        }
    }

    /// The types by their names, in the order of those.
    private func options(_ classes: [String]) -> [HASelectOption<String>] {
        let domain = model.mainEntity.map { String($0.entityId.prefix { $0 != "." }) } ?? ""
        return classes.map { deviceClass in
            HASelectOption(
                id: deviceClass,
                title: Current.localized
                    .frontend("ui::dialogs::entity_registry::editor::device_classes::\(domain)::\(deviceClass)")
                    ?? registriesStrings.entities.deviceClassName(domain, deviceClass)
            )
        }
        .sorted { $0.title.localizedStandardCompare($1.title) == .orderedAscending }
    }
}

#Preview {
    let host = DashboardIntegrationsPreviewFixtures.host()
    return VStack {
        MatterAddedDeviceForm(host: host, model: MatterAddDeviceModel(host: host))
    }
    .padding()
    .environmentObject(host.context)
}
