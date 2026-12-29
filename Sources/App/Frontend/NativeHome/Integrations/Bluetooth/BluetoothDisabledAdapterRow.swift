import HADashboardPanelsKit
import SwiftUI

/// A disabled adapter in the adapters' list (`ha-list-item-base.disabled`): its name, that it was
/// disabled, and the button that enables it again.
struct BluetoothDisabledAdapterRow: View {
    let headline: String
    let supportingText: String
    let enable: String
    let onEnable: () -> Void

    var body: some View {
        HStack(spacing: DesignSystem.Spaces.two) {
            Group {
                HAListItemIcon(icon: .devicesIcon)
                HAListItemText(headline: headline, supportingText: supportingText)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .opacity(0.5)
            Button(enable, action: onEnable)
                .buttonStyle(.haCompact(appearance: .plain))
        }
        .padding(.vertical, DesignSystem.Spaces.one)
        .padding(.horizontal, DesignSystem.Spaces.oneAndHalf)
        .frame(maxWidth: .infinity, minHeight: 48)
        .haThemedText()
        .background(Color.haCardBackground)
    }
}

#Preview {
    HAGroupedList {
        BluetoothDisabledAdapterRow(
            headline: "hci1 (00:1A:7D:DA:71:99)",
            supportingText: "Disabled by user",
            enable: "Enable",
            onEnable: {}
        )
    }
    .padding()
}
