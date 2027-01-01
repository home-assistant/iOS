import HADashboardUIKit
import SwiftUI

/// The form of a device's trigger, condition or action (`ha-automation-trigger-device` and its
/// like): the device, what it offers of the kind (`device_automation/<kind>/list`), and the
/// extra fields the picked one takes (`device_automation/<kind>/capabilities`).
struct DashboardAutomationDeviceForm<Host: DashboardAutomationsHost>: View {
    @Environment(\.dashboardAutomationsStrings) private var strings
    @Environment(\.haComponentStyle) private var style
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject var host: Host
    let kind: AutomationElementKind
    @Binding var value: HADashboardValue
    let isReadOnly: Bool
    @State private var offered: [HADashboardValue] = []
    @State private var extraFields: [HADashboardFormField] = []
    @State private var hasLoaded = false

    /// What tells two of a device's automations apart (`deviceAutomationIdentifiers`).
    private static var identifiers: [String] {
        ["device_id", "domain", "entity_id", "type", "subtype", "event"]
    }

    private var deviceId: String {
        value["device_id"]?.stringValue ?? ""
    }

    private var selected: Int? {
        offered.firstIndex { candidate in
            Self.identifiers.allSatisfy { candidate[$0] == value[$0] }
        }
    }

    var body: some View {
        if style == .platformRow {
            // On the fields together, each of their rows would load.
            loading(deviceField)
            fields
        } else {
            loading(VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
                deviceField
                fields
            })
        }
    }

    private var deviceField: some View {
        DashboardSelectorView(
            selector: HADashboardSelector(["device": .object([:])]) ?? .template,
            value: Binding(
                get: { deviceId.isEmpty ? nil : .string(deviceId) },
                set: { pick(device: $0?.stringValue ?? "") }
            ),
            label: strings.elements.fieldLabel(kind: kind, type: "device", field: "device_id"),
            isRequired: true,
            isDisabled: isReadOnly
        )
    }

    @ViewBuilder
    private var fields: some View {
        let words = strings.elements
        let describer = context.automationDescriber(words)
        Group {
            if deviceId.isEmpty {
                HAInputHelperText(words.deviceRequired)
            } else if hasLoaded, offered.isEmpty {
                HAInputHelperText(words.deviceOffersNone)
            } else if !offered.isEmpty {
                HASelect(
                    label: title,
                    options: offered.enumerated().map { index, automation in
                        HASelectOption(id: index, title: describer.describe(automation, kind: kind))
                    },
                    selection: Binding(get: { selected ?? -1 }, set: pick(automation:))
                )
                .disabled(isReadOnly)
            }
            if !extraFields.isEmpty {
                DashboardFormView(
                    fields: extraFields,
                    data: DashboardAutomationBindings.form($value),
                    isDisabled: isReadOnly,
                    label: { field, _ in words.fieldLabel(kind: kind, type: "device", field: field.name) }
                )
            }
        }
    }

    private func loading(_ content: some View) -> some View {
        content.task(id: deviceId) {
            await loadOffered()
        }
        .task(id: selected) {
            await loadExtraFields()
        }
    }

    private var title: String {
        switch kind {
        case .trigger: strings.elements.deviceTrigger
        case .condition: strings.elements.deviceCondition
        case .action, .unknown: strings.elements.deviceAction
        }
    }

    private func loadOffered() async {
        guard !deviceId.isEmpty else {
            offered = []
            return
        }
        let answer = await host.automations(.deviceAutomations(kind: kind, deviceId: deviceId)) { $0.arrayValue }
        // Another device was picked meanwhile.
        guard !Task.isCancelled else {
            return
        }
        offered = answer ?? []
        hasLoaded = true
    }

    private func loadExtraFields() async {
        guard selected != nil else {
            extraFields = []
            return
        }
        let answer = await host.automations(.deviceAutomationCapabilities(kind: kind, automation: value)) {
            HADashboardFormField.fields($0["extra_fields"])
        }
        guard !Task.isCancelled else {
            return
        }
        extraFields = answer ?? []
    }

    /// The row's own keys, which another device or another of its automations keeps.
    private var rowFields: [String: HADashboardValue] {
        (value.objectValue ?? [:]).filter { kind.rowKeys.contains($0.key) }
    }

    private func pick(device: String) {
        var fields = rowFields
        fields["device_id"] = .string(device)
        fields["domain"] = ""
        fields["entity_id"] = ""
        switch kind {
        case .trigger: fields["trigger"] = "device"
        case .condition: fields["condition"] = "device"
        default: break
        }
        value = .object(fields)
    }

    private func pick(automation index: Int) {
        guard offered.indices.contains(index), let automation = offered[index].objectValue else {
            return
        }
        // What the server lists of an automation only says how it is shown.
        value = .object(automation.filter { $0.key != "metadata" }.merging(rowFields) { _, row in row })
    }
}

#Preview {
    ScrollView {
        DashboardAutomationDeviceForm(
            host: DashboardPanelsPreviewHost(context: DashboardConfigPreviewFixtures.context),
            kind: .trigger,
            value: .constant([
                "trigger": "device", "device_id": "ceiling_light", "domain": "light", "type": "turned_on",
                "entity_id": "light.ceiling",
            ]),
            isReadOnly: false
        )
        .padding()
    }
    .environmentObject(DashboardConfigPreviewFixtures.context)
}
