import HADashboardUIKit
import SwiftUI

/// The form of a choose action (`ha-automation-action-choose`): its options in order, each with
/// the conditions that pick it and the actions it runs, and the actions run when none is picked.
struct DashboardAutomationChooseForm<Host: DashboardAutomationsHost>: View {
    @Environment(\.dashboardAutomationsStrings) private var strings
    @Environment(\.haComponentStyle) private var style
    @ObservedObject var host: Host
    @Binding var value: HADashboardValue
    let isReadOnly: Bool

    private var options: Binding<[HADashboardValue]> {
        DashboardAutomationBindings.list($value, "choose")
    }

    var body: some View {
        let words = strings.elements
        DashboardFieldStack(spacing: DesignSystem.Spaces.two) {
            ForEach(Array(options.wrappedValue.enumerated()), id: \.offset) { index, _ in
                let option = DashboardAutomationBindings.element(options, at: index)
                if style == .platformRow {
                    Section {
                        HStack {
                            Text(words.chooseOption(index + 1))
                                .font(.headline)
                            Spacer()
                            removeButton(index)
                                .buttonStyle(.borderless)
                        }
                    }
                } else {
                    HStack {
                        HASectionTitle(words.chooseOption(index + 1))
                        Spacer()
                        removeButton(index)
                            .haFont(.footnote)
                    }
                }
                DashboardAutomationElementList(
                    host: host,
                    title: words.chooseConditions,
                    kind: .condition,
                    elements: DashboardAutomationBindings.list(option, "conditions"),
                    isReadOnly: isReadOnly
                )
                DashboardAutomationElementList(
                    host: host,
                    title: words.chooseSequence,
                    kind: .action,
                    elements: DashboardAutomationBindings.list(option, "sequence"),
                    isReadOnly: isReadOnly
                )
            }
            if !isReadOnly {
                if style == .platformRow {
                    Section { addButton }
                } else {
                    addButton
                        .buttonStyle(.secondaryButton)
                }
            }
            DashboardAutomationElementList(
                host: host,
                title: words.chooseDefault,
                kind: .action,
                elements: DashboardAutomationBindings.list($value, "default"),
                isReadOnly: isReadOnly
            )
        }
    }

    @ViewBuilder
    private func removeButton(_ index: Int) -> some View {
        if !isReadOnly {
            Button(strings.elements.removeOption, role: .destructive) {
                if options.wrappedValue.indices.contains(index) {
                    options.wrappedValue.remove(at: index)
                }
            }
        }
    }

    private var addButton: some View {
        Button(strings.elements.addOption) {
            options.wrappedValue.append(["conditions": [], "sequence": []])
        }
    }
}

#Preview {
    NavigationStack {
        ScrollView {
            DashboardAutomationChooseForm(
                host: DashboardPanelsPreviewHost(context: DashboardConfigPreviewFixtures.context),
                value: .constant(DashboardEditorPreviewFixtures.morningLights["actions"]?.arrayValue?.last ?? .null),
                isReadOnly: false
            )
            .padding()
        }
    }
    .environmentObject(DashboardConfigPreviewFixtures.context)
}
