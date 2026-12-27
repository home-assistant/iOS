import HADashboardPanelsKit
import SwiftUI

/// A row of the advertisement and connection monitors' tables: the address as its headline, the
/// name and the device under it, and what the table's last columns say at its end.
struct BluetoothMonitorRow: View {
    let address: String
    let name: String
    /// The registry's device for the address; the table writes "-" when there is none.
    let device: String?
    /// The last columns, top to bottom: when it was updated and the RSSI.
    var trailing: [String] = []
    /// What a tap does; a row that does nothing is not a button.
    var action: (() -> Void)?

    private var supportingText: String {
        [name == address ? nil : name, device ?? "-"].compactMap { $0 }.joined(separator: " · ")
    }

    var body: some View {
        if let action {
            HAListItemButton(action: action) {
                content
            } start: {
                EmptyView()
            } end: {
                EmptyView()
            }
        } else {
            content
                .padding(.vertical, DesignSystem.Spaces.oneAndHalf)
                .padding(.horizontal, DesignSystem.Spaces.oneAndHalf)
                .frame(maxWidth: .infinity, minHeight: 48)
                .haThemedText()
                .background(Color.haCardBackground)
        }
    }

    private var content: some View {
        HStack(spacing: DesignSystem.Spaces.one) {
            HAListItemText(headline: address, supportingText: supportingText)
                .frame(maxWidth: .infinity, alignment: .leading)
            VStack(alignment: .trailing, spacing: .zero) {
                ForEach(trailing, id: \.self) { text in
                    Text(text)
                        .haFont(.system(size: 12))
                        .foregroundStyle(.secondary)
                }
            }
        }
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    HAGroupedList(header: "Home Assistant Yellow (Attic)") {
        BluetoothMonitorRow(
            address: "A4:C1:38:5B:0F:21",
            name: "LYWSD03MMC",
            device: "Bedroom thermometer",
            trailing: ["4 seconds ago", "-62"],
            action: {}
        )
        BluetoothMonitorRow(address: "C8:47:8C:12:34:56", name: "C8:47:8C:12:34:56", device: nil)
    }
    .padding()
}
