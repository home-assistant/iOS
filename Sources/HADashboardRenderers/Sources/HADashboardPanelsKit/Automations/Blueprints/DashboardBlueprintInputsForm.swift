import HADashboardUIKit
import SwiftUI

/// The form that asks for a blueprint's inputs, in an automation or a script made from it
/// (`blueprint-generic-editor`): what the blueprint is for, then each input by its selector, its
/// name over it and what it is for under it, sections folding away.
///
/// A field shows the input's value, or its default when none is given; only the inputs that were
/// changed are written to `input`, which is the configuration's `use_blueprint.input`.
public struct DashboardBlueprintInputsForm: View {
    @Environment(\.dashboardAutomationsStrings) private var strings
    private let blueprint: Blueprint
    @Binding private var input: [String: HADashboardValue]
    private let isDisabled: Bool

    public init(blueprint: Blueprint, input: Binding<[String: HADashboardValue]>, isDisabled: Bool = false) {
        self.blueprint = blueprint
        _input = input
        self.isDisabled = isDisabled
    }

    public var body: some View {
        DashboardFieldStack(spacing: DesignSystem.Spaces.two) {
            if let error = blueprint.error {
                HAAlertView(strings.blueprints.errorInBlueprint(error), alertType: .error)
            } else {
                if let description = blueprint.description, !description.isEmpty {
                    HAMarkdownText(description)
                }
                if blueprint.inputs.isEmpty {
                    Text(strings.blueprints.noInputs)
                        .haTextStyle(.secondary)
                } else {
                    DashboardFormView(
                        fields: blueprint.formFields,
                        data: Binding(
                            get: { blueprint.values(for: input) },
                            set: { input = blueprint.input(input, changedTo: $0) }
                        ),
                        isDisabled: isDisabled,
                        label: { field, _ in
                            blueprint.input(field.name)?.title ?? blueprint.section(field.name)?.title ?? field.name
                        },
                        helper: { field, _ in
                            blueprint.input(field.name)?.description ?? blueprint.section(field.name)?.description
                        }
                    )
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#Preview {
    ScrollView {
        DashboardBlueprintInputsForm(
            blueprint: Blueprint.list(
                from: DashboardBlueprintPreviewFixtures.list(domain: .automation),
                domain: .automation
            ).first ?? Blueprint(path: "motion_light.yaml", domain: .automation, name: "Motion-activated Light"),
            input: .constant([:])
        )
        .padding()
    }
    .environmentObject(DashboardConfigPreviewFixtures.context)
}
