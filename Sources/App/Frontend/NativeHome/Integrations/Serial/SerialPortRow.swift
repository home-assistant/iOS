import HADashboardPanelsKit
import Shared
import SwiftUI

/// A serial port: what kind it is, its name and serial number, and the integrations that could
/// use it while none does. A connected one opens its information.
struct SerialPortRow: View {
    let port: SerialPort
    let integrationName: (String) -> String
    let showInformation: () -> Void

    private enum Constants {
        static let iconSize: CGFloat = 24
        static let iconWidth: CGFloat = 40
    }

    /// What is said under the name.
    private var details: [String] {
        let integrations = port.usableIntegrations.map(integrationName).joined(separator: ", ")
        return [
            port.serialNumber.flatMap { serialNumber in
                serialNumber.isEmpty ? nil : FrontendStrings.format(
                    FrontendStrings.uiPanelConfigSerialSerialNumber,
                    ["serial_number": serialNumber]
                )
            },
            integrations.isEmpty ? nil : FrontendStrings.format(
                FrontendStrings.uiPanelConfigSerialCanBeUsedWith,
                ["integrations": integrations]
            ),
        ].compactMap { $0 }
    }

    var body: some View {
        if port.isPresent {
            Button(action: showInformation) {
                HStack(spacing: DesignSystem.Spaces.one) {
                    label
                    Spacer(minLength: .zero)
                    Image(systemSymbol: .infoCircle)
                        .foregroundStyle(Color.accentColor)
                        .accessibilityHidden(true)
                }
                .contentShape(Rectangle())
            }
            .haTextTint()
            .accessibilityHint(FrontendStrings.uiPanelConfigSerialPortInformation)
        } else {
            label
                .accessibilityElement(children: .combine)
        }
    }

    private var label: some View {
        HStack(spacing: .zero) {
            icon
                .haTextStyle(port.isPresent ? .primary : .secondary)
                .frame(width: Constants.iconWidth, alignment: .leading)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(port.name)
                    .haTextStyle(.primary)
                ForEach(details, id: \.self) { detail in
                    Text(detail)
                        .haFont(.footnote)
                        .haTextStyle(.secondary)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
        }
        .haThemedFont()
    }

    @ViewBuilder
    private var icon: some View {
        if port.isPresent {
            switch port.type {
            case .serialProxy: DashboardIntegrationIcon(domain: "esphome", size: Constants.iconSize)
            case .integration: MaterialDesignIconsImage(icon: .connectionIcon, size: Constants.iconSize)
            case .usb: MaterialDesignIconsImage(icon: .usbIcon, size: Constants.iconSize)
            case .embedded, .unnamed: MaterialDesignIconsImage(icon: .memoryIcon, size: Constants.iconSize)
            }
        } else {
            MaterialDesignIconsImage(icon: .powerPlugOffIcon, size: Constants.iconSize)
        }
    }
}

#Preview {
    HAInsetList {
        ForEach(SerialPort.list(from: DashboardSerialPreviewServer().ports)) { port in
            SerialPortRow(port: port, integrationName: { $0 }, showInformation: {})
        }
    }
}
