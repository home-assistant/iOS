import HADashboardPanelsKit
import SwiftUI

/// What an advertisement holds (`dialog-bluetooth-device-info`), in a sheet under the system's
/// bar: the device's address, name and scanner, then the advertisement's manufacturer data,
/// service data and service UUIDs, each byte written as `0xAB`, and the raw advertisement when the
/// scanner keeps it. It can be copied as JSON, and leads to the device's page when the registry
/// knows the device.
struct BluetoothDeviceInfoView<Host: DashboardIntegrationsHost>: View {
    @Environment(\.dashboardIntegrationsStrings) private var allStrings
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var host: Host
    let advertisement: BluetoothAdvertisement
    /// The device the registry has for the address.
    let deviceId: String?

    private var strings: DashboardBluetoothStrings {
        allStrings.bluetooth
    }

    var body: some View {
        IntegrationPageScroll {
            HAGroupedList {
                HAListItemValue(label: strings.address, value: advertisement.address)
                HAListItemValue(label: strings.name, value: advertisement.name)
                HAListItemValue(label: strings.source, value: advertisement.source)
            }
            Text(strings.advertisementData)
                .haFont(.title3)
            if !advertisement.manufacturerData.isEmpty {
                HAGroupedList(header: strings.manufacturerData) {
                    ForEach(advertisement.manufacturerData.sorted { $0.key < $1.key }, id: \.key) { key, value in
                        HAListItemValue(label: key, value: BluetoothHex.bytes(value))
                    }
                }
            }
            if !advertisement.serviceData.isEmpty {
                HAGroupedList(header: strings.serviceData) {
                    ForEach(advertisement.serviceData.sorted { $0.key < $1.key }, id: \.key) { key, value in
                        HAListItemValue(label: key, value: BluetoothHex.bytes(value))
                    }
                }
            }
            if !advertisement.serviceUUIDs.isEmpty {
                HAGroupedList(header: strings.serviceUUIDs) {
                    ForEach(advertisement.serviceUUIDs, id: \.self) { uuid in
                        HAListItemText(headline: uuid)
                            .padding(DesignSystem.Spaces.oneAndHalf)
                            .frame(maxWidth: .infinity, minHeight: 40, alignment: .leading)
                            .haThemedText()
                            .background(Color.haCardBackground)
                    }
                }
            }
            if let raw = advertisement.raw {
                HAGroupedList(header: strings.rawAdvertisement) {
                    HACodeText(BluetoothHex.bytes(raw))
                        .padding(DesignSystem.Spaces.oneAndHalf)
                        .haThemedText()
                        .background(Color.haCardBackground)
                }
            }
        }
        .dashboardBottomButtons {
            HStack(spacing: DesignSystem.Spaces.one) {
                Button(strings.copyToClipboard) {
                    UIPasteboard.general.string = BluetoothDeviceInfoText.json(advertisement.value)
                }
                .buttonStyle(.haCompact(appearance: .plain))
                Spacer(minLength: .zero)
                if let deviceId {
                    Button(strings.openDevice) {
                        dismiss()
                        host.context.perform(.navigate(path: "/config/devices/device/\(deviceId)"))
                    }
                    .buttonStyle(.haCompact())
                }
            }
        }
        .navigationTitle(strings.deviceInformation)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                CloseButton()
            }
        }
    }
}

#Preview {
    let host = DashboardIntegrationsPreviewFixtures.host()
    return NavigationStack {
        if let advertisement = DashboardBluetoothPreviewServer.advertisements.arrayValue?.first
            .flatMap(BluetoothAdvertisement.init(value:)) {
            BluetoothDeviceInfoView(host: host, advertisement: advertisement, deviceId: "thermometer")
        }
    }
}
