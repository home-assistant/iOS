import HADashboardPanelsKit
import Shared
import SwiftUI

/// A device that is joining the Zigbee network (`zha-device-pairing-status-card`): how far its
/// setup is under a bar in the primary colour (the success colour once it is ready), its model
/// and maker once it was interviewed, its addresses while it is being set up, and once it is
/// ready its name, its entities and the way to its page.
///
/// The frontend's card lets the device be renamed and given an area right there
/// (`zha-device-card`); here that is done on the device's own page, which the card leads to.
struct ZHAPairingStatusCard: View {
    @Environment(\.haRadii) private var radii
    let device: ZHADevice
    /// What a tap on the row that leads to the device's page does when nothing draws it.
    var onUnavailable: () -> Void = {}

    var body: some View {
        let status = device.pairingStatus ?? .unknown
        let tint = status == .initialized ? Color.haSuccessColor : Color.haPrimary
        VStack(spacing: .zero) {
            VStack(spacing: 2) {
                Text(ZHAWords.pairingTitle(status))
                    .haFont(.system(size: 20, weight: .medium))
                Text(ZHAWords.pairingStatusText(status))
                    .haFont(.system(size: 14))
            }
            .foregroundStyle(.white)
            .padding(DesignSystem.Spaces.one)
            .frame(maxWidth: .infinity)
            .background(tint)
            VStack(spacing: DesignSystem.Spaces.half) {
                if status == .interviewComplete || status == .configured {
                    Text(device.model ?? "")
                        .haFont(.system(size: 16, weight: .medium))
                    Text(FrontendStrings.format(
                        FrontendStrings.uiDialogsZhaDeviceInfoManuf,
                        ["manufacturer": device.manufacturer ?? ""]
                    ))
                    .haFont(.system(size: 14))
                    .foregroundStyle(.secondary)
                }
                if status.isIncomplete {
                    Text("IEEE: \(device.ieee)")
                    Text("NWK: \(device.formattedNWK ?? "")")
                }
                if status == .initialized {
                    Text(device.displayName)
                        .haFont(.system(size: 16, weight: .medium))
                    Text(
                        [
                            device.model,
                            device.manufacturer.map { FrontendStrings.format(
                                FrontendStrings.uiDialogsZhaDeviceInfoManuf,
                                ["manufacturer": $0]
                            ) },
                        ].compactMap { $0 }
                            .joined(separator: " ")
                    )
                    .foregroundStyle(.secondary)
                    ForEach(Array(device.entities.enumerated()), id: \.offset) { _, entity in
                        Text(entity.displayName(deviceName: device.displayName))
                    }
                }
            }
            .haFont(.system(size: 14))
            .multilineTextAlignment(.center)
            .padding(DesignSystem.Spaces.two)
            .frame(maxWidth: .infinity)
            .haThemedText()
            .background(Color.haCardBackground)
            if status == .initialized, let registryId = device.deviceRegistryId {
                IntegrationLinkRow(
                    path: "/config/devices/device/\(registryId)",
                    headline: FrontendStrings.uiPanelConfigZhaGroupsOpenDevice,
                    icon: .devicesIcon,
                    onUnavailable: onUnavailable
                )
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: radii(DesignSystem.CornerRadius.oneAndHalf)))
        .overlay {
            RoundedRectangle(cornerRadius: radii(DesignSystem.CornerRadius.oneAndHalf))
                .strokeBorder(tint, lineWidth: 1)
        }
        .accessibilityElement(children: .contain)
    }
}

#Preview {
    VStack(spacing: 16) {
        ZHAPairingStatusCard(device: ZHADevice(
            ieee: "a4:c1:38:0e:55:21:9b:07", name: "TS0201", nwk: 30111, manufacturer: "_TZ3000_xr3htd96",
            model: "TS0201", pairingStatus: .interviewComplete
        ))
        ZHAPairingStatusCard(device: ZHADevice(
            ieee: "a4:c1:38:0e:55:21:9b:07", name: "Temperature sensor", manufacturer: "_TZ3000_xr3htd96",
            model: "TS0201", entities: [ZHAEntityReference(name: "Temperature")], deviceRegistryId: "abc",
            pairingStatus: .initialized
        ))
    }
    .padding()
}
