import HADashboardUIKit
import SwiftUI

/// A device the Supervisor sees attached (`dialog-hardware-available`'s entry), pushed from the
/// hardware page: its name, subsystem, path, stable id and attributes.
struct DashboardHardwareDeviceView: View {
    @Environment(\.dashboardPanelStrings) private var panelStrings
    let device: HardwareDevice

    private var strings: DashboardSystemStrings {
        panelStrings.system
    }

    var body: some View {
        HAInsetList {
            Section {
                LabeledContent(strings.hardwareName, value: device.name)
                LabeledContent(strings.hardwareSubsystem, value: device.subsystem)
                LabeledContent(strings.hardwareDevicePath, value: device.devicePath)
                ForEach(device.links, id: \.self) { link in
                    LabeledContent(strings.hardwareId, value: link)
                }
            }
            .textSelection(.enabled)
            if !device.attributes.isEmpty {
                Section(strings.hardwareAttributes) {
                    ForEach(device.attributes.keys.sorted(), id: \.self) { key in
                        LabeledContent(key, value: device.attributes[key] ?? "")
                            .haFont(.footnote.monospaced())
                    }
                }
            }
        }
        .navigationTitle(device.name)
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        DashboardHardwareDeviceView(device: HardwareDevice(
            name: "ttyUSB0",
            subsystem: "tty",
            devicePath: "/dev/ttyUSB0",
            links: ["/dev/serial/by-id/usb-Nabu_Casa_ZBT-1"],
            attributes: ["ID_VENDOR": "Nabu Casa"]
        ))
    }
}
