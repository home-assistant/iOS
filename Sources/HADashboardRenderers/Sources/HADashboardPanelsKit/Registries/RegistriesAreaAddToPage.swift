import HADashboardUIKit
import SwiftUI

/// What an area can be added to (`dialog-area-add-to`): a new automation, as its trigger,
/// condition or action, a new script, as its action, and a new scene when the area has entities a
/// scene keeps. Each row leaves the sheet for the page that starts it.
struct RegistriesAreaAddToPage<Host: DashboardRegistriesHost>: View {
    @Environment(\.registriesStrings) private var strings
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject var host: Host
    let areaId: String
    @State private var entities: [ConfigEntity] = []

    private var options: [RegistriesDeviceAddTo] {
        let sceneEntityIds = RegistriesDeviceAddTo.sceneEntityIds(of: entities) { entityId in
            context.states.entity(entityId) != nil
        }
        return RegistriesDeviceAddTo.options(
            canCreateScene: context.hass.components.contains("scene") && !sceneEntityIds.isEmpty
        )
    }

    var body: some View {
        let options = options
        HAInsetList {
            section(strings.devices.automationsHeading, options: options.filter {
                $0.automationKind != nil && $0 != .scriptAction
            })
            section(strings.devices.scriptsHeading, options: options.filter { $0 == .scriptAction })
            section(strings.devices.scenesHeading, options: options.filter { $0 == .scene })
        }
        .navigationTitle(strings.devices.addToTitle(context.hass.area(areaId)?.name ?? areaId))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                CloseButton()
            }
        }
        .task(id: areaId) {
            guard let registries = await ConfigRegistries.load(from: host) else { return }
            entities = registries.entities(ofArea: areaId)
        }
    }

    @ViewBuilder
    private func section(_ title: String, options: [RegistriesDeviceAddTo]) -> some View {
        if !options.isEmpty {
            Section(title) {
                ForEach(options, id: \.self) { option in
                    Button {
                        dismiss()
                        context.perform(.navigate(path: option.path(forAreaId: areaId)))
                    } label: {
                        DashboardConfigRow(title: strings.devices.addToOption(option)) {
                            DashboardConfigIcon(icon: option.icon)
                        }
                    }
                }
            }
        }
    }
}

#Preview {
    let host = DashboardRegistriesPreviewHost()
    return NavigationStack {
        RegistriesAreaAddToPage(host: host, areaId: "living_room")
    }
    .environmentObject(host.context)
}
