import HAKit
import SFSafeSymbols
import SwiftUI

/// Everything the server says about an entity: its id, its state, when it changed, and every
/// attribute, or the same as YAML. The app's side of the frontend's `ha-more-info-details`,
/// drawn as the frontend draws it: two framed lists of facts.
struct DashboardMoreInfoDetailsScreen: View {
    @EnvironmentObject private var context: DashboardContext
    @State private var showsYAML = false
    @State private var hasCopied = false

    let entity: HAEntity

    /// How long the tick stays after the id was copied, as the frontend's does.
    private static let copyFeedbackDuration: Duration = .seconds(4)

    var body: some View {
        ScrollView(showsYAML ? [.vertical, .horizontal] : .vertical) {
            if showsYAML {
                yaml
            } else {
                facts
            }
        }
        .background(Color.haCardBackground.ignoresSafeArea())
        .navigationTitle(context.strings.moreInfoDetails)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showsYAML.toggle()
                } label: {
                    Image(systemSymbol: .curlybraces)
                }
                .tint(.primary)
                .accessibilityLabel(context.strings.detailsYAML)
                .accessibilityAddTraits(showsYAML ? .isSelected : [])
            }
        }
        .task(id: hasCopied) {
            guard hasCopied else { return }
            try? await Task.sleep(for: Self.copyFeedbackDuration)
            hasCopied = false
        }
    }

    private var facts: some View {
        let presenter = context.presenter
        let attributes = entity.attributes.dictionary.keys
            .map { (name: $0, label: presenter.attributeName($0, of: entity)) }
            .sorted { $0.label.localizedStandardCompare($1.label) == .orderedAscending }
        return VStack(spacing: DesignSystem.Spaces.three) {
            HAGroupedList(header: context.strings.detailsEntity) {
                HAListItemButton(
                    label: context.strings.detailsEntityId,
                    value: entity.entityId,
                    endIcon: hasCopied ? .checkIcon : .contentCopyIcon
                ) {
                    UIPasteboard.general.string = entity.entityId
                    hasCopied = true
                }
                .accessibilityHint(hasCopied ? context.strings.detailsCopied : context.strings.detailsCopy)
                HAListItemValue(label: context.strings.detailsState, value: presenter.stateText(entity))
                HAListItemValue(
                    label: context.strings.detailsLastChanged,
                    value: presenter.dateTimeWithSecondsText(entity.lastChanged)
                )
                HAListItemValue(
                    label: context.strings.detailsLastUpdated,
                    value: presenter.dateTimeWithSecondsText(entity.lastUpdated)
                )
            }
            HAGroupedList(header: context.strings.detailsAttributes) {
                if attributes.isEmpty {
                    Text(context.strings.detailsNone)
                        .font(.system(size: 14))
                        .foregroundStyle(.secondary)
                        .padding(.vertical, DesignSystem.Spaces.oneAndHalf)
                        .padding(.horizontal, DesignSystem.Spaces.two)
                        .frame(maxWidth: .infinity)
                        .background(Color.haCardBackground)
                }
                ForEach(attributes, id: \.name) { attribute in
                    HAListItemValue(label: attribute.label, value: text(of: attribute.name))
                }
            }
        }
        // `--ha-space-6` around the lists, as the frontend's view has.
        .padding(DesignSystem.Spaces.three)
    }

    /// An attribute's value in words. What an entity can do is said by the names of its
    /// features, "None" when it has none, as the frontend's `_renderFeatures` writes it.
    private func text(of attribute: String) -> String {
        if attribute == "supported_features", let features = entity.attributes.dictionary[attribute] as? Int,
           let names = EntityFeatureNames.names(domain: entity.domain, supportedFeatures: features) {
            return names.isEmpty ? context.strings.detailsNone : names.joined(separator: ", ")
        }
        return context.presenter.attributeText(attribute, of: entity)
    }

    private var yaml: some View {
        Text(YAMLText.text([
            ("entity_id", entity.entityId),
            ("state", entity.state),
            ("last_changed", Self.timestamp.string(from: entity.lastChanged)),
            ("last_updated", Self.timestamp.string(from: entity.lastUpdated)),
            ("attributes", entity.attributes.dictionary),
        ]))
        .font(.system(size: 13, design: .monospaced))
        .textSelection(.enabled)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(DesignSystem.Spaces.three)
    }

    /// How the server writes the moment of a state.
    private static let timestamp: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return formatter
    }()
}

#Preview {
    if let entity = DashboardPreviewFixtures.context.states.entity("light.ceiling") {
        NavigationStack {
            DashboardMoreInfoDetailsScreen(entity: entity)
        }
        .environmentObject(DashboardPreviewFixtures.context)
    }
}
