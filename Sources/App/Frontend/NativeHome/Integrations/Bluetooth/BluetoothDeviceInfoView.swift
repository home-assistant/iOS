import HADashboardPanelsKit
import Shared
import SwiftUI

/// What an advertisement holds (`dialog-bluetooth-device-info`), in a sheet under the system's
/// bar: the device's address, name and scanner, then the advertisement's manufacturer data,
/// service data and service UUIDs, each byte written as `0xAB`, and the raw advertisement when the
/// scanner keeps it. It can be copied as JSON, and leads to the device's page when the registry
/// knows the device.
struct BluetoothDeviceInfoView<Host: DashboardIntegrationsHost>: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var host: Host
    let advertisement: BluetoothAdvertisement
    /// The device the registry has for the address.
    let deviceId: String?

    var body: some View {
        IntegrationPageScroll {
            HAGroupedList {
                HAListItemValue(label: FrontendStrings.uiPanelConfigBluetoothAddress, value: advertisement.address)
                HAListItemValue(label: FrontendStrings.uiPanelConfigBluetoothName, value: advertisement.name)
                HAListItemValue(label: FrontendStrings.uiPanelConfigBluetoothSource, value: advertisement.source)
            }
            Text(FrontendStrings.uiPanelConfigBluetoothAdvertisementData)
                .haFont(.title3)
            if !advertisement.manufacturerData.isEmpty {
                HAGroupedList(header: FrontendStrings.uiPanelConfigBluetoothManufacturerData) {
                    ForEach(advertisement.manufacturerData.sorted { $0.key < $1.key }, id: \.key) { key, value in
                        HAListItemValue(label: key, value: BluetoothHex.bytes(value))
                    }
                }
            }
            if !advertisement.serviceData.isEmpty {
                HAGroupedList(header: FrontendStrings.uiPanelConfigBluetoothServiceData) {
                    ForEach(advertisement.serviceData.sorted { $0.key < $1.key }, id: \.key) { key, value in
                        HAListItemValue(label: key, value: BluetoothHex.bytes(value))
                    }
                }
            }
            if !advertisement.serviceUUIDs.isEmpty {
                HAGroupedList(header: FrontendStrings.uiPanelConfigBluetoothServiceUuids) {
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
                HAGroupedList(header: FrontendStrings.uiPanelConfigBluetoothRawAdvertisement) {
                    HACodeText(BluetoothHex.bytes(raw))
                        .padding(DesignSystem.Spaces.oneAndHalf)
                        .haThemedText()
                        .background(Color.haCardBackground)
                }
            }
        }
        .dashboardBottomButtons {
            HStack(spacing: DesignSystem.Spaces.one) {
                Button(FrontendStrings.uiPanelConfigAutomationEditorCopyToClipboard) {
                    UIPasteboard.general.string = BluetoothDeviceInfoText.json(advertisement.value)
                }
                .buttonStyle(.haCompact(appearance: .plain))
                Spacer(minLength: .zero)
                if let deviceId {
                    Button(FrontendStrings.uiPanelConfigBluetoothOpenDevice) {
                        dismiss()
                        host.context.perform(.navigate(path: "/config/devices/device/\(deviceId)"))
                    }
                    .buttonStyle(.haCompact())
                }
            }
        }
        .navigationTitle(FrontendStrings.uiPanelConfigBluetoothDeviceInformation)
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
