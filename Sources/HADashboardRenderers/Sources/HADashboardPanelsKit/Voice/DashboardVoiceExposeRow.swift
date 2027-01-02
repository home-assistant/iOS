import HADashboardUIKit
import SwiftUI

/// An entity of the expose page: its icon, its name and area, its aliases, the assistants it is
/// exposed to, and the button that stops exposing it. A tap opens the entity's voice settings, by
/// their address; while rows are being selected, it selects the row instead.
struct DashboardVoiceExposeRow<Host: DashboardVoiceHost>: View {
    @Environment(\.dashboardVoiceStrings) private var strings
    @Environment(\.dashboardConfigDestination) private var destination
    @ObservedObject var host: Host
    let row: VoiceExposureRow
    let aliases: [String]
    /// Whether the row is selected; `nil` while rows are not being selected.
    let isSelected: Bool?
    let onSelect: () -> Void
    let onRemove: () -> Void

    /// The entity's settings page for voice assistants, which the registries' pages draw.
    private var address: String {
        "/config/entities/entity/\(row.entityId)"
    }

    var body: some View {
        HStack(spacing: DesignSystem.Spaces.oneAndHalf) {
            entity
            // Beside what opens the entity, not in it: a button in a link's label is not reliably tapped.
            if isSelected == nil {
                removeButton
            }
        }
        .padding(.vertical, DesignSystem.Spaces.one)
        .padding(.horizontal, DesignSystem.Spaces.oneAndHalf)
        .frame(maxWidth: .infinity, minHeight: 48)
        .haThemedText()
        .background(Color.haCardBackground)
    }

    @ViewBuilder private var entity: some View {
        if isSelected != nil {
            Button(action: onSelect) {
                label
            }
            .buttonStyle(.plain)
        } else if let page = destination(address) {
            NavigationLink {
                page
            } label: {
                label
            }
            .buttonStyle(.plain)
        } else {
            Button {
                host.context.perform(.navigate(path: address))
            } label: {
                label
            }
            .buttonStyle(.plain)
        }
    }

    private var label: some View {
        let context = host.context
        return HStack(spacing: DesignSystem.Spaces.oneAndHalf) {
            if let isSelected {
                MaterialDesignIconsImage(
                    icon: isSelected ? .checkboxMarkedIcon : .checkboxBlankOutlineIcon,
                    size: 24
                )
                .haTextStyle(.secondary, unless: isSelected ? Color.haPrimary : nil)
            }
            MaterialDesignIconsImage(
                icon: context.presenter.icon(entityId: row.entityId, entity: context.states.entity(row.entityId)),
                size: 24
            )
            .haTextStyle(.secondary)
            VStack(alignment: .leading, spacing: 2) {
                Text(context.entityName(row.entityId))
                    .haFont(.system(size: 14))
                    .haTextStyle(.primary)
                if let area = context.hass.context(of: row.entityId).area?.name {
                    Text(area)
                        .haFont(.system(size: 12))
                        .foregroundStyle(.secondary)
                }
                Text(details)
                    .haFont(.system(size: 12))
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .contentShape(Rectangle())
    }

    private var removeButton: some View {
        Button(action: onRemove) {
            MaterialDesignIconsImage(icon: .closeCircleOutlineIcon, size: 24)
                .haTextStyle(.secondary)
                .frame(width: 40, height: 40)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(strings.remove)
        // The YAML configuration decides what it exposes: nothing here to take back.
        .disabled(row.assistants.allSatisfy(row.manualAssistants.contains))
    }

    /// The assistants the entity is exposed to, then its aliases: the one it has, or how many.
    private var details: String {
        var parts = [row.assistants.map(strings.assistantName).joined(separator: ", ")]
        if aliases.count == 1 {
            parts.append(aliases[0])
        } else if aliases.count > 1 {
            parts.append(strings.aliasesCount(aliases.count))
        }
        return parts.filter { !$0.isEmpty }.joined(separator: " · ")
    }
}

#Preview {
    DashboardVoiceExposeRow(
        host: DashboardVoicePreviewHost(),
        row: VoiceExposureRow(entityId: "light.ceiling", assistants: [.assist, .alexa]),
        aliases: ["Big light"],
        isSelected: nil,
        onSelect: {},
        onRemove: {}
    )
}
