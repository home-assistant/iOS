import HADashboardUIKit
import SwiftUI

/// A row with a checkbox, a name and what is said under it (`ha-checkbox` with a description), as
/// the network adapters are ticked.
struct DashboardMachineCheckRow: View {
    let title: String
    var description: String?
    var hint: String?
    let isOn: Bool
    let action: (Bool) -> Void

    var body: some View {
        Button {
            action(!isOn)
        } label: {
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                Image(systemSymbol: isOn ? .checkmarkSquareFill : .square)
                    .font(.title3)
                    .haTextStyle(.secondary, unless: isOn ? Color.haPrimary : nil)
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .haTextStyle(.primary)
                    if let description, !description.isEmpty {
                        Text(description)
                            .haFont(.footnote)
                            .haTextStyle(.secondary)
                    }
                    if let hint, !hint.isEmpty {
                        Text(hint)
                            .haFont(.caption)
                            .haTextStyle(.secondary)
                    }
                }
                .multilineTextAlignment(.leading)
            }
        }
        .accessibilityAddTraits(isOn ? .isSelected : [])
        .haThemedFont()
    }
}

#Preview {
    List {
        DashboardMachineCheckRow(
            title: "Autoconfigure",
            description: "Detected: end0 (192.0.2.10/24)",
            hint: "Uncheck to manually select network adapters",
            isOn: true,
            action: { _ in }
        )
        DashboardMachineCheckRow(title: "Adapter: wlan0", description: "192.0.2.11/24", isOn: false, action: { _ in })
    }
}
