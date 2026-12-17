import HAKit
import SFSafeSymbols
import SwiftUI

/// Everything the server says about an entity: its id, its state, when it changed, and every
/// attribute, or the same as YAML. The app's side of the frontend's `ha-more-info-details`.
struct DashboardMoreInfoDetailsScreen: View {
    @EnvironmentObject private var context: DashboardContext
    @State private var showsYAML = false
    @State private var hasCopied = false

    let entity: HAEntity

    var body: some View {
        let presenter = context.presenter
        let attributes = entity.attributes.dictionary.keys
            .map { (name: $0, label: presenter.attributeName($0, of: entity)) }
            .sorted { $0.label.localizedStandardCompare($1.label) == .orderedAscending }
        Group {
            if showsYAML {
                ScrollView([.vertical, .horizontal]) {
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
                    .padding(DesignSystem.Spaces.two)
                }
            } else {
                List {
                    Section(context.strings.detailsEntity) {
                        Button {
                            UIPasteboard.general.string = entity.entityId
                            hasCopied = true
                        } label: {
                            LabeledContent(context.strings.detailsEntityId) {
                                HStack(spacing: DesignSystem.Spaces.one) {
                                    Text(entity.entityId)
                                    Image(systemSymbol: hasCopied ? .checkmark : .docOnDoc)
                                }
                            }
                        }
                        .tint(.primary)
                        .accessibilityHint(context.strings.detailsCopy)
                        LabeledContent(context.strings.detailsState, value: presenter.stateText(entity))
                        LabeledContent(
                            context.strings.detailsLastChanged,
                            value: presenter.dateTimeWithSecondsText(entity.lastChanged)
                        )
                        LabeledContent(
                            context.strings.detailsLastUpdated,
                            value: presenter.dateTimeWithSecondsText(entity.lastUpdated)
                        )
                    }
                    Section(context.strings.detailsAttributes) {
                        if attributes.isEmpty {
                            Text(context.strings.detailsNone)
                                .foregroundStyle(.secondary)
                        }
                        ForEach(attributes, id: \.name) { attribute in
                            LabeledContent(attribute.label, value: presenter.attributeText(attribute.name, of: entity))
                        }
                    }
                }
            }
        }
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
            try? await Task.sleep(for: .seconds(2))
            hasCopied = false
        }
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
