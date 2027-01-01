import HADashboardUIKit
import SwiftUI

/// What a device can be added to (`ha-device-add-to-dialog`): a new automation, as its trigger,
/// condition or action, a new script, as its action, and a new scene of its entities when it has
/// any a scene keeps. An automation's or a script's row first lists what the device offers as that;
/// the page that starts each is reached by its address, once the sheet is gone.
struct RegistriesDeviceAddToPage<Host: DashboardRegistriesHost>: View {
    @Environment(\.registriesStrings) private var strings
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject var host: Host
    let device: ConfigDevice
    /// The device's entities, which decide whether a scene can be made of it.
    var entities: [ConfigEntity] = []
    /// Words of the server's the lists are given rather than read, for previews and tests.
    var words: [String: String] = [:]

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
        .navigationTitle(strings.devices.addToTitle(
            device.displayName ?? strings.devices.unnamedDevice(strings.devices.typeName(device.isService))
        ))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                CloseButton()
            }
        }
    }

    @ViewBuilder
    private func section(_ title: String, options: [RegistriesDeviceAddTo]) -> some View {
        if !options.isEmpty {
            Section(title) {
                ForEach(options, id: \.self) { option in
                    if option.automationKind != nil {
                        NavigationLink {
                            RegistriesDeviceAutomationsPage(host: host, device: device, option: option, words: words) {
                                go(to: $0)
                            }
                        } label: {
                            label(of: option)
                        }
                    } else {
                        Button {
                            go(to: option.path(forDeviceId: device.id))
                        } label: {
                            label(of: option)
                        }
                    }
                }
            }
        }
    }

    private func label(of option: RegistriesDeviceAddTo) -> some View {
        DashboardConfigRow(title: strings.devices.addToOption(option)) {
            DashboardConfigIcon(icon: option.icon)
        }
    }

    /// Leaves the sheet, then asks the app for the page at an address.
    private func go(to path: String) {
        dismiss()
        context.perform(.navigate(path: path))
    }
}

#Preview {
    let host = DashboardRegistriesPreviewHost()
    return NavigationStack {
        RegistriesDeviceAddToPage(
            host: host,
            device: ConfigDevice(id: "ceiling_light", name: "Ceiling light"),
            entities: [ConfigEntity(entityId: "light.ceiling", platform: "hue")],
            words: RegistriesPreviewFixtures.deviceAutomationWords
        )
    }
    .environmentObject(host.context)
}
