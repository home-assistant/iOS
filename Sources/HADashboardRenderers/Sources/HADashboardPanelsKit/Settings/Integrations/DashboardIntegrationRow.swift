import HADashboardUIKit
import SwiftUI

/// An integration as the integrations page lists it (`ha-integration-card`): its icon, its name,
/// and what it counts, or in red or orange what is wrong with its entries.
struct DashboardIntegrationRow: View {
    @Environment(\.dashboardPanelStrings) private var strings
    let card: IntegrationCard

    /// `CARD_STATE_LEVEL`: the colour an entry's state is said in, `nil` when it is fine.
    private var statusColor: Color? {
        switch card.state {
        case .setupError, .setupRetry, .migrationError: .haErrorColor
        case .notLoaded, .failedUnload: .haWarningColor
        default: nil
        }
    }

    /// `_computeSupportingText`.
    private var supporting: String {
        let isProgress = card.state == .setupInProgress || card.state == .unloadInProgress
        guard let summary = card.summary else {
            return isProgress ? strings.config.entryState(card.state) : strings.config.integrationsNoDevicesOrEntities
        }
        if summary.attention > 0 {
            return strings.config.entriesAttention(summary.attention, summary.count, summary.attentionState)
        }
        if isProgress {
            return strings.config.entryState(card.state)
        }
        return switch summary.unit {
        case .devices: strings.config.countDevices(summary.count)
        case .services: strings.config.countServices(summary.count)
        case .entities: strings.config.countEntities(summary.count)
        case .entries: strings.config.countEntries(summary.count)
        }
    }

    var body: some View {
        HStack(spacing: DesignSystem.Spaces.oneAndHalf) {
            DashboardIntegrationIcon(domain: card.domain)
                .opacity(card.entries.allSatisfy { $0.isDisabled || $0.isIgnored } ? 0.5 : 1)
            VStack(alignment: .leading, spacing: 2) {
                Text(card.name)
                    .haTextStyle(.primary)
                HStack(spacing: 4) {
                    if let statusColor {
                        Image(systemSymbol: .exclamationmarkCircleFill)
                            .foregroundStyle(statusColor)
                    }
                    Text(supporting)
                        .haTextStyle(.secondary, unless: statusColor)
                }
                .haFont(.subheadline)
            }
            .lineLimit(2)
        }
        .haThemedFont()
    }
}

#Preview {
    List {
        DashboardIntegrationRow(card: IntegrationCard(
            domain: "shelly",
            name: "Shelly",
            entries: [ConfigEntry(entryId: "s", domain: "shelly", title: "Plug", state: .setupRetry)],
            registries: ConfigRegistries()
        ))
    }
}
