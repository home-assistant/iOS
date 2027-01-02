import HADashboardRuntimeKit
import HADashboardUIKit
import SwiftUI

/// The editor of one configuration under its preview: the tabs of its visual editor, or its YAML with
/// why there is nothing else.
struct DashboardConfigEditorContent: View {
    @EnvironmentObject private var editing: DashboardConfigEditing
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject var model: DashboardConfigEditorModel
    @Binding var value: HADashboardValue
    let isRoot: Bool
    @State private var selected: String?

    private var words: DashboardFrontendWords {
        context.strings.form.words
    }

    var body: some View {
        switch (model.isYAML, model.form(for: value)) {
        case let (false, .success(form)):
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.three) {
                let kinds = kinds(form)
                if kinds.count > 1 {
                    HATabGroup(
                        tabs: kinds.map { HATabItem(id: $0.rawValue, name: name($0)) },
                        selection: Binding(get: { tab(kinds)?.rawValue }, set: { selected = $0 })
                    )
                }
                if let kind = tab(kinds) {
                    content(kind, form)
                        .id(kind)
                }
            }
        case let (_, form):
            DashboardConfigYAMLEditor(model: model, value: $value, problem: problem(form))
        }
    }

    private func problem(_ form: Result<DashboardConfigForm, DashboardConfigFormProblem>)
        -> DashboardConfigFormProblem? {
        guard case let .failure(problem) = form else {
            return nil
        }
        return problem
    }

    private func kinds(_ form: DashboardConfigForm) -> [DashboardConfigFormTabKind] {
        let isConditional = value["type"]?.stringValue == DashboardCardType.conditional.rawValue
        return DashboardConfigEditorTabs.kinds(
            form: form.tabs.map(\.kind),
            isInGrid: isRoot && editing.grid != nil,
            hasVisibility: isRoot && !isConditional && ![.viewHeader, .viewFooter].contains(model.kind)
        )
    }

    private func name(_ kind: DashboardConfigFormTabKind) -> String {
        switch kind {
        case .conditions, .card: words.text("card.conditional.\(kind.rawValue)")
        default: words.text("\(editing.wordBase).tab_\(kind.rawValue)")
        }
    }

    private func tab(_ kinds: [DashboardConfigFormTabKind]) -> DashboardConfigFormTabKind? {
        kinds.first { $0.rawValue == selected } ?? kinds.first
    }

    /// The tabs by what they show, each erased: the form of a card is a large type of its own.
    private func content(_ kind: DashboardConfigFormTabKind, _ form: DashboardConfigForm) -> AnyView {
        switch kind {
        case .layout:
            AnyView(DashboardConfigLayoutEditor(value: $value, grid: editing.grid))
        case .visibility where model.kind == .view:
            AnyView(DashboardConfigViewVisibilityEditor(value: $value))
        case .visibility:
            AnyView(DashboardConfigVisibilityEditor(value: $value))
        case .strategy:
            AnyView(DashboardConfigStrategyEditor(value: $value, context: context))
        case .background:
            AnyView(VStack(alignment: .leading, spacing: DesignSystem.Spaces.three) {
                DashboardConfigBackgroundPreview(view: value)
                fields(form, kind)
            })
        case .extras:
            AnyView(VStack(alignment: .leading, spacing: DesignSystem.Spaces.three) {
                fields(form, .extras)
                if isRoot {
                    HAFormExpandable(title: words.text("\(editing.wordBase).tab_visibility"), icon: .eyeIcon) {
                        DashboardConfigVisibilityEditor(value: $value)
                    }
                }
            })
        default:
            AnyView(fields(form, kind))
        }
    }

    private func fields(_ form: DashboardConfigForm, _ kind: DashboardConfigFormTabKind) -> some View {
        DashboardConfigFormContent(model: model, value: $value, form: form, tab: kind)
    }
}

#Preview {
    ScrollView {
        DashboardConfigEditorContent(
            model: DashboardConfigEditorModel(
                kind: .card,
                value: DashboardConfigPreviewCards.entities,
                context: DashboardPanelsPreviewFixtures.context
            ),
            value: .constant(DashboardConfigPreviewCards.entities),
            isRoot: true
        )
        .padding()
    }
    .dashboardConfigPreview(DashboardConfigPreviewCards.entities)
}
