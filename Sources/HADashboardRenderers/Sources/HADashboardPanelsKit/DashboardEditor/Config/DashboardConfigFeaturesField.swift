import HADashboardRuntimeKit
import HADashboardUIKit
import SwiftUI

/// The features of a card (`hui-card-features-editor`): those it has, with the ones that have nothing
/// to show for its entity marked, and the ones it can be given.
struct DashboardConfigFeaturesField: View {
    @EnvironmentObject private var context: DashboardContext
    let request: DashboardSelectorRequest
    /// The only types the card takes, `nil` for all.
    let types: [String]?

    private var words: DashboardFrontendWords {
        context.strings.form.words
    }

    private var entityId: String? {
        request.fieldContext["entity_id"]?.stringArrayValue?.first
    }

    private var areaId: String? {
        request.fieldContext["area_id"]?.stringValue
    }

    var body: some View {
        let values = request.list
        let offered = offered
        VStack(alignment: .leading, spacing: DesignSystem.Spaces.one) {
            DashboardConfigItemList(
                title: request.label,
                items: values.wrappedValue.map {
                    .feature($0, entityId: entityId, areaId: areaId, context: context)
                },
                values: values,
                removeLabel: words.text("features.remove")
            ) { index in
                page(values, index)
            }
            if !offered.isEmpty {
                DashboardConfigAddMenu(title: words.text("features.add"), options: offered) {
                    values.wrappedValue.append($0)
                }
            } else if values.wrappedValue.isEmpty {
                HAAlertView(words.text("features.no_compatible_available"), alertType: .info)
            }
        }
    }

    /// The editor of a feature that has something to set and to show; a custom one is written as YAML.
    private func page(_ values: Binding<[HADashboardValue]>, _ index: Int) -> AnyView? {
        let type = DashboardCardFeatureType(type: values.wrappedValue[index]["type"]?.stringValue)
        guard type == .unknown || (type.isEditable && isSupported(type)) else {
            return nil
        }
        return AnyView(DashboardConfigEditorPage(
            kind: .feature,
            value: DashboardAutomationBindings.element(values, at: index),
            title: words.text("sub-element-editor.types.feature"),
            context: context,
            surroundings: request.fieldContext
        ))
    }

    private func isSupported(_ type: DashboardCardFeatureType) -> Bool {
        type.isSupported(
            entity: entityId.flatMap(context.states.entity),
            hasArea: areaId.flatMap(context.hass.area) != nil
        )
    }

    private var offered: [DashboardConfigAddOption] {
        DashboardCardFeatureType.offered
            .filter { types?.contains($0.rawValue) != false && isSupported($0) }
            .map {
                DashboardConfigAddOption(
                    id: $0.rawValue,
                    title: words.text("features.types.\($0.rawValue).label"),
                    value: .object($0.stub)
                )
            }
            .sorted { $0.title.localizedStandardCompare($1.title) == .orderedAscending }
    }
}

#Preview {
    NavigationStack {
        DashboardConfigFeaturesField(
            request: DashboardSelectorRequest(
                selector: .uiCardFeatures(options: [:]),
                value: .constant(DashboardConfigPreviewCards.tile["features"]),
                label: "Features",
                fieldContext: ["entity_id": "light.ceiling"]
            ),
            types: nil
        )
        .padding()
    }
    .dashboardConfigPreview(DashboardConfigPreviewCards.tile)
}
