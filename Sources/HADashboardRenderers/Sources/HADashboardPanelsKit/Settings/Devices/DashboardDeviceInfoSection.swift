import HADashboardUIKit
import SwiftUI

/// What a device is (`ha-device-info-card`): its model, its maker, what it is part of and
/// connected through, its versions, serial number, addresses, area and labels.
struct DashboardDeviceInfoSection<Host: DashboardPanelsHost>: View {
    @Environment(\.dashboardPanelStrings) private var strings
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject var host: Host
    let device: ConfigDevice
    let registries: ConfigRegistries

    /// "Hue color lamp (LCT015)", or whichever of the two it has.
    private var model: String? {
        switch (device.model, device.modelId) {
        case let (model?, modelId?): "\(model) (\(modelId))"
        case let (model?, nil): model
        case let (nil, modelId?): modelId
        case (nil, nil): nil
        }
    }

    private var details: [String] {
        var details: [String] = []
        if let version = device.swVersion {
            details.append(
                device.isService && device.hwVersion == nil
                    ? strings.config.deviceVersion(version)
                    : strings.config.deviceFirmware(version)
            )
        }
        if let version = device.hwVersion {
            details.append(strings.config.deviceHardware(version))
        }
        if let serial = device.serialNumber {
            details.append(strings.config.deviceSerialNumber(serial))
        }
        for connection in device.connections where connection.count == 2 {
            let type = connection[0] == "mac" ? "MAC" : connection[0].capitalized
            details.append("\(type): \(connection[1].uppercased())")
        }
        return details
    }

    var body: some View {
        Section(device.isService ? strings.config.serviceInfoHeading : strings.config.deviceInfoHeading) {
            if model != nil || device.manufacturer != nil {
                VStack(alignment: .leading, spacing: 2) {
                    if let model {
                        Text(model)
                    }
                    if let manufacturer = device.manufacturer {
                        Text(strings.config.deviceManufacturer(manufacturer))
                            .haFont(.subheadline)
                            .haTextStyle(.secondary)
                    }
                }
            }
            if let parent = registries.device(device.parentDeviceId) {
                linked(strings.config.devicePartOfLabel, parent)
            }
            if let via = registries.device(device.viaDeviceId) {
                linked(strings.config.deviceConnectedVia, via)
            }
            ForEach(details, id: \.self) { detail in
                Text(detail)
                    .haFont(.subheadline)
                    .haTextStyle(.secondary)
                    .textSelection(.enabled)
            }
            if let area = context.hass.area(device.areaId) {
                NavigationLink {
                    RegistriesDestinationOr(address: RegistriesRoute.area(areaId: area.areaId).address) {
                        DashboardAreaPage(host: host, areaId: area.areaId)
                    }
                    .modifier(host.surroundings())
                } label: {
                    LabeledContent(strings.config.columnArea, value: area.name)
                }
            }
        }
    }

    private func linked(_ title: String, _ other: ConfigDevice) -> some View {
        NavigationLink {
            RegistriesDestinationOr(address: RegistriesRoute.device(deviceId: other.id).address) {
                DashboardDevicePage(host: host, deviceId: other.id)
            }
            .modifier(host.surroundings())
        } label: {
            LabeledContent(title, value: other.displayName ?? strings.config.unnamedDevice)
        }
    }
}

#Preview {
    NavigationStack {
        List {
            DashboardDeviceInfoSection(
                host: DashboardPanelsPreviewHost(context: DashboardConfigPreviewFixtures.context),
                device: ConfigDevice(id: "d", name: "Lamp", manufacturer: "Signify", model: "Hue", swVersion: "1.0"),
                registries: ConfigRegistries()
            )
        }
    }
    .environmentObject(DashboardConfigPreviewFixtures.context)
}
