import HADashboardPanelsKit
import SwiftUI

/// An adapter in the adapters' list (`ha-list-item-button` of `bluetooth-adapter-info-page`): its
/// name, where it is, how it scans and how many of its connection slots are in use; a button that
/// opens its options when it has any; and the way to its connections.
struct BluetoothAdapterRow: View {
    @Environment(\.haTextColors) private var textColors
    @Environment(\.dashboardConfigDestination) private var destination
    let headline: String
    let supportingText: String
    /// The connection monitor's address, searched for this adapter.
    let path: String
    /// What the options button is called; `nil` when there are no options to open.
    let optionsLabel: String?
    let onOptions: () -> Void
    let onUnavailable: () -> Void
    @State private var isPushed = false

    var body: some View {
        HStack(spacing: .zero) {
            HAListItemButton(action: open) {
                HAListItemText(headline: headline, supportingText: supportingText, wrapsSupportingText: true)
            } start: {
                HAListItemIcon(icon: .devicesIcon)
            } end: {
                EmptyView()
            }
            if let optionsLabel {
                Button(action: onOptions) {
                    MaterialDesignIconsImage(icon: .cogOutlineIcon, size: 24)
                        .frame(width: 44, height: 44)
                }
                .buttonStyle(.plain)
                .foregroundStyle(textColors.primary.opacity(0.75))
                .accessibilityLabel(optionsLabel)
            }
            Button(action: open) {
                HAListItemIcon(icon: .chevronRightIcon)
                    .foregroundStyle(textColors.primary.opacity(0.75))
                    .padding(.trailing, DesignSystem.Spaces.oneAndHalf)
                    .frame(maxHeight: .infinity)
            }
            .buttonStyle(.plain)
            .accessibilityHidden(true)
        }
        .haThemedText()
        .background(Color.haCardBackground)
        .navigationDestination(isPresented: $isPushed) {
            destination(path)
        }
    }

    private func open() {
        if destination(path) != nil {
            isPushed = true
        } else {
            onUnavailable()
        }
    }
}

#Preview {
    NavigationStack {
        HAGroupedList {
            BluetoothAdapterRow(
                headline: "Home Assistant Yellow",
                supportingText: "Attic · Active scanning · 2/5 connections",
                path: "/config/bluetooth/connection-monitor?source=00:1A:7D:DA:71:13",
                optionsLabel: "Configure Bluetooth options",
                onOptions: {},
                onUnavailable: {}
            )
        }
        .padding()
    }
}
