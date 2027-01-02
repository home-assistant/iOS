import HADashboardRuntimeKit
import HADashboardUIKit
import SwiftUI

/// The dialog of a view (`hui-dialog-edit-view`): its settings, its background and who sees it. A view
/// that a strategy fills is edited without its strategy, which stays as it is.
struct DashboardViewEditorSheet: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var model: DashboardEditorModel
    @EnvironmentObject private var context: DashboardContext
    @StateObject private var editing: DashboardConfigEditing
    @State private var problem: String?
    @State private var asksToConvert = false

    /// Which view, `nil` for a new one.
    private let index: Int?
    /// The view as it is on the dashboard.
    private let stored: HADashboardValue?
    /// The view as the dialog opened with it.
    private let original: HADashboardValue

    private static let strategyKey = "strategy"

    /// - Parameter change: what is changed in it already, for the pictures of the tests.
    init(
        index: Int?,
        model: DashboardEditorModel,
        services: DashboardConfigServices,
        change: (inout [String: HADashboardValue]) -> Void = { _ in }
    ) {
        let views = model.document.views
        let stored = index.flatMap { views.indices.contains($0) ? views[$0] : nil }
        var shown = (stored ?? DashboardViewSettings.new).objectValue ?? [:]
        shown[Self.strategyKey] = nil
        self.index = index
        self.stored = stored
        self.original = .object(shown)
        change(&shown)
        _editing = StateObject(wrappedValue: DashboardConfigEditing(
            root: .object(shown),
            kind: .view,
            dashboard: model.document.raw,
            strings: model.strings,
            clipboard: model.clipboard,
            services: services,
            // The address of a new view follows its title until it is written by hand.
            adjust: { changed, before in
                stored == nil ? DashboardViewSettings.suggestingPath(changed, before: before) : changed
            }
        ))
    }

    var body: some View {
        DashboardEditorDialog(editing: editing, isChanged: isChanged) {
            DashboardConfigEditorPage(
                kind: .view,
                value: $editing.root,
                title: title,
                context: context,
                isRoot: true,
                notice: AnyView(notice)
            )
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    ConfirmButton(model.strings.save) {
                        save()
                    }
                    .disabled(!canSave)
                }
                if let index {
                    ToolbarItem(placement: .secondaryAction) {
                        Button(model.strings.deleteView, role: .destructive) {
                            dismiss()
                            model.ask(.deleteView(index))
                        }
                    }
                }
            }
        }
        .onChange(of: editing.root) { view in
            problem = nil
            editing.errors = pathError(view).map { ["path": $0] } ?? [:]
        }
        .alert(words.text("edit_view.convert_view_title"), isPresented: $asksToConvert) {
            Button(words.text("edit_view.convert_view_action")) {
                convert()
            }
            Button(model.strings.cancel, role: .cancel) {}
        } message: {
            Text(words.text("edit_view.convert_view_text"))
        }
    }

    private var words: DashboardFrontendWords {
        context.strings.form.words
    }

    private var title: String {
        guard index != nil else {
            return model.strings.addView
        }
        guard let title = editing.root["title"]?.stringValue, !title.isEmpty else {
            return model.strings.viewConfiguration
        }
        return model.strings.namedViewConfiguration(title)
    }

    private var isChanged: Bool {
        editing.hasProblem || editing.root != original
    }

    private var layoutProblem: DashboardViewSettings.LayoutProblem? {
        DashboardViewSettings.layoutProblem(editing.root, original: stored)
    }

    private var canSave: Bool {
        (index == nil || isChanged) && !editing.hasProblem && layoutProblem == nil && pathError(editing.root) == nil
    }

    @ViewBuilder
    private var notice: some View {
        if let problem {
            HAAlertView(problem, alertType: .error)
        }
        switch layoutProblem {
        case .convertible:
            HAAlertView(title: nil, alertType: .info) {
                Text(words.text("edit_view.card_to_section_convert"))
            } action: {
                Button(words.text("edit_view.convert_view")) {
                    asksToConvert = true
                }
                .buttonStyle(.haCompact(appearance: .plain))
            }
        case .notSupported:
            HAAlertView(words.text("edit_view.section_to_card_not_supported"), alertType: .warning)
        case nil:
            EmptyView()
        }
    }

    private func pathError(_ view: HADashboardValue) -> String? {
        switch DashboardViewSettings.pathProblem(view["path"]?.stringValue) {
        case .invalid: words.text("edit_view.error_invalid_path")
        case .number: words.text("edit_view.error_number")
        case nil: nil
        }
    }

    private func save() {
        var view = DashboardViewSettings.saved(editing.root, original: stored == nil ? nil : original)
        if let strategy = stored?[Self.strategyKey] {
            var object = view.objectValue ?? [:]
            object[Self.strategyKey] = strategy
            view = .object(object)
        }
        finish(model.save(view: view, viewIndex: index))
    }

    /// Adds a view of sections beside this one, which keeps its cards (`_convertToSection`).
    private func convert() {
        finish(model.save(view: DashboardViewSettings.converted(editing.root), viewIndex: nil))
    }

    private func finish(_ problem: String?) {
        self.problem = problem
        if problem == nil {
            dismiss()
        }
    }
}

#Preview {
    let host = DashboardEditorDemoFixtures.host()
    DashboardViewEditorSheet(
        index: 0,
        model: DashboardEditorDemoFixtures.model(host: host),
        services: DashboardConfigServices(host: host)
    )
    .dashboardEditorPreview()
}
