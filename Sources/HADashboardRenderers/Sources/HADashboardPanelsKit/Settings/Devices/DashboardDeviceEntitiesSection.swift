import HADashboardUIKit
import SwiftUI

/// One card of a device's entities (`ha-device-entities-card`): the enabled ones with their
/// state or their switch, hidden ones said to be, and the disabled ones behind a
/// "+2 disabled entities" row, which a device that is disabled itself has open.
struct DashboardDeviceEntitiesSection: View {
    @Environment(\.dashboardPanelStrings) private var strings
    @EnvironmentObject private var context: DashboardContext
    let title: String
    let list: DeviceEntityList
    @State private var showsDisabled: Bool

    init(title: String, entities: [ConfigEntity], deviceName: String, showsDisabled: Bool = false) {
        self.title = title
        self.list = DeviceEntityList(entities: entities, deviceName: deviceName)
        self._showsDisabled = State(initialValue: showsDisabled)
    }

    var body: some View {
        Section(title) {
            ForEach(list.enabled) { item in
                row(item, name: item.entity.isHidden ? "\(item.name) (\(strings.config.entityHidden))" : item.name)
            }
            if !list.disabled.isEmpty {
                if showsDisabled {
                    ForEach(list.disabled) { item in
                        row(item, name: item.name)
                    }
                }
                Button(
                    showsDisabled ? strings.config.entitiesShowLess : strings.config
                        .entitiesDisabled(list.disabled.count)
                ) {
                    withAnimation {
                        showsDisabled.toggle()
                    }
                }
            }
        }
    }

    private func row(_ item: DeviceEntityList.Item, name: String) -> some View {
        DashboardDeviceEntityRow(entity: context.states.observable(for: item.entity.entityId), name: name)
    }
}

#Preview {
    List {
        DashboardDeviceEntitiesSection(
            title: "Controls",
            entities: [
                ConfigEntity(entityId: "light.ceiling", platform: "hue"),
                ConfigEntity(
                    entityId: "sensor.power",
                    originalName: "Power",
                    platform: "hue",
                    disabledBy: .integration
                ),
            ],
            deviceName: "Ceiling light"
        )
    }
    .environmentObject(DashboardConfigPreviewFixtures.context)
}
