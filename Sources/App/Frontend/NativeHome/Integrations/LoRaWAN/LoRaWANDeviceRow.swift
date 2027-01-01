import HADashboardPanelsKit
import Shared
import SwiftUI

/// A device of the network: the icon of the integration that set it up, its name and model, and
/// what is said of it at the end of the row, one thing under the other. One that is set up has a
/// page to go to; another opens what the network knows of it.
struct LoRaWANDeviceRow: View {
    let device: LoRaWANDevice
    /// The integration that set it up; `nil` leaves the icon's place empty.
    let domain: String?
    /// What the row says under the name.
    let description: String
    let trailing: [String]
    /// The battery's level, or the plug of a device that needs none.
    var showsPower = false
    let action: () -> Void

    private enum Constants {
        static let iconSize: CGFloat = 24
        static let iconWidth: CGFloat = 40
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: .zero) {
                Group {
                    if let domain {
                        DashboardIntegrationIcon(domain: domain, size: Constants.iconSize)
                    } else {
                        Color.clear.frame(height: Constants.iconSize)
                    }
                }
                .frame(width: Constants.iconWidth, alignment: .leading)
                VStack(alignment: .leading, spacing: 2) {
                    Text(device.name)
                        .haTextStyle(.primary)
                    if !description.isEmpty {
                        Text(description)
                            .haFont(.footnote)
                            .haTextStyle(.secondary)
                    }
                }
                .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: DesignSystem.Spaces.one)
                VStack(alignment: .trailing, spacing: 2) {
                    ForEach(trailing, id: \.self) { text in
                        Text(text)
                    }
                    if showsPower {
                        if device.hasExternalPower {
                            MaterialDesignIconsImage(icon: .powerPlugIcon, size: 16)
                                .accessibilityLabel(FrontendStrings.uiPanelConfigLorawanExternalPower)
                        } else if let level = device.batteryLevel {
                            Text(verbatim: "\(Int(level.rounded()))%")
                                .accessibilityLabel(Text(
                                    verbatim: "\(FrontendStrings.uiPanelConfigLorawanBattery), \(Int(level.rounded()))%"
                                ))
                        }
                    }
                }
                .haFont(.footnote)
                .haTextStyle(.secondary)
                .multilineTextAlignment(.trailing)
                Group {
                    if device.pageAddress != nil {
                        Image(systemSymbol: .chevronForward)
                            .font(.footnote.weight(.semibold))
                            .haTextStyle(.tertiary)
                    } else {
                        Image(systemSymbol: .infoCircle)
                            .foregroundStyle(Color.accentColor)
                    }
                }
                .padding(.leading, DesignSystem.Spaces.one)
                .accessibilityHidden(true)
            }
            .haThemedFont()
            .contentShape(Rectangle())
        }
        .haTextTint()
    }
}

#Preview {
    HAInsetList {
        ForEach(LoRaWANNetwork(value: DashboardLoRaWANPreviewServer.network).devices) { device in
            LoRaWANDeviceRow(
                device: device,
                domain: nil,
                description: device.identity,
                trailing: ["5 minutes ago", "-97 dBm"],
                showsPower: true,
                action: {}
            )
        }
    }
}
