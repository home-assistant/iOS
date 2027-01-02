import HADashboardUIKit
import SwiftUI

/// The automations, scripts and scenes something has to do with a device (the "Related" card of
/// `ha-config-device-page`): a section for each there are any of, or one that says there are
/// none, and a row that adds the device to one.
struct DashboardDeviceRelatedSections<Host: DashboardPanelsHost>: View {
    @Environment(\.registriesStrings) private var strings
    @ObservedObject var host: Host
    let device: ConfigDevice
    let related: RelatedItems
    /// Adds the device to one; `nil` for someone who may not.
    var onAddTo: (() -> Void)?

    private var groups: [(title: String, ids: [String])] {
        [
            (strings.devices.automationsHeading, related[.automation]),
            (strings.devices.scriptsHeading, related[.script]),
            (strings.devices.scenesHeading, related[.scene]),
        ].filter { !$0.1.isEmpty }
    }

    var body: some View {
        let groups = groups
        ForEach(groups, id: \.title) { group in
            Section(group.title) {
                ForEach(group.ids, id: \.self) { entityId in
                    DashboardAutomationLink(host: host, entityId: entityId)
                }
            }
        }
        if groups.isEmpty {
            Section(strings.devices.relatedHeading) {
                DashboardConfigEmptyRow(
                    text: strings.devices.relatedNone(strings.devices.typeName(device.isService))
                )
                addButton
            }
        } else if onAddTo != nil {
            Section {
                addButton
            }
        }
    }

    @ViewBuilder
    private var addButton: some View {
        if let onAddTo {
            Button(action: onAddTo) {
                Label(strings.devices.addTo, systemSymbol: .plus)
            }
            .disabled(device.disabledBy != nil)
        }
    }
}

#Preview {
    NavigationStack {
        List {
            DashboardDeviceRelatedSections(
                host: DashboardPanelsPreviewHost(context: DashboardConfigPreviewFixtures.context),
                device: ConfigDevice(id: "ceiling_light", name: "Ceiling light"),
                related: RelatedItems(ids: [.automation: ["automation.morning_lights"]])
            ) {}
        }
    }
    .environmentObject(DashboardConfigPreviewFixtures.context)
}
