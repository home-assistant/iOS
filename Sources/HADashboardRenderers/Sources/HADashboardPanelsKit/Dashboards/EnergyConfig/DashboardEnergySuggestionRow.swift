import HADashboardUIKit
import SwiftUI

/// A meter that is not in the energy dashboard: its name, which opens its details, the area it is
/// in, what it can be added as when that is a choice, and the buttons that add it and that dismiss
/// or restore it.
struct DashboardEnergySuggestionRow: View {
    @Environment(\.dashboardsStrings) private var allStrings
    let suggestion: EnergyMeterSuggestion
    let name: String
    let area: String?
    /// "Dismiss", or "Restore" for a dismissed one.
    let actionTitle: String
    let onOpen: () -> Void
    let onAdd: (EnergySuggestionSlot) -> Void
    let onAction: () async -> Void

    @State private var slot: EnergySuggestionSlot?
    @State private var isBusy = false

    private var strings: DashboardsEnergyStrings {
        allStrings.energy
    }

    /// The only thing the meter can be, or what was chosen.
    private var chosen: EnergySuggestionSlot? {
        suggestion.slots.count == 1 ? suggestion.slots.first : slot
    }

    var body: some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spaces.oneAndHalf) {
            Button(action: onOpen) {
                Label {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(name)
                            .haTextStyle(.primary)
                        if let area {
                            Text(area)
                                .haFont(.footnote)
                                .haTextStyle(.secondary)
                        }
                    }
                } icon: {
                    MaterialDesignIconsImage(icon: icon, size: 24)
                        .haTextStyle(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            if suggestion.slots.count > 1 {
                HASelect(
                    label: strings.text("suggestions.slot"),
                    options: suggestion.slots.map {
                        HASelectOption(id: EnergySuggestionSlot?.some($0), title: strings.slot($0))
                    },
                    selection: $slot
                )
            }
            HStack(spacing: DesignSystem.Spaces.one) {
                Spacer()
                Button(actionTitle) {
                    Task {
                        isBusy = true
                        await onAction()
                        isBusy = false
                    }
                }
                .buttonStyle(.haCompact(appearance: .plain))
                .disabled(isBusy)
                Button(strings.text("suggestions.add")) {
                    if let chosen {
                        onAdd(chosen)
                    }
                }
                .buttonStyle(.haCompact())
                .disabled(chosen == nil || isBusy)
            }
        }
        .padding(.vertical, DesignSystem.Spaces.half)
        .accessibilityElement(children: .contain)
        .accessibilityLabel(name)
    }

    private var icon: MaterialDesignIcons {
        switch suggestion.tab {
        case .gas: .fireIcon
        case .water: .waterIcon
        case .heat: .radiatorIcon
        case .electricity, .unknown: .flashIcon
        }
    }
}

#Preview {
    HAInsetList {
        DashboardEnergySuggestionRow(
            suggestion: EnergyMeterSuggestion(
                statisticId: "sensor.coffee_machine_energy",
                tab: .electricity,
                slots: [.gridImport, .solar, .device]
            ),
            name: "Coffee machine Energy",
            area: "Kitchen",
            actionTitle: "Dismiss",
            onOpen: {},
            onAdd: { _ in },
            onAction: {}
        )
    }
}
