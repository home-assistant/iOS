import HADashboardRuntimeKit
import HADashboardUIKit
import SwiftUI

/// The page that edits one configuration, with how the card looks over it: the card of the dialog, or
/// a part of it on a page of its own (`hui-sub-element-editor`).
struct DashboardConfigEditorPage: View {
    @EnvironmentObject private var editing: DashboardConfigEditing
    @EnvironmentObject private var context: DashboardContext
    @StateObject private var model: DashboardConfigEditorModel
    @Binding private var value: HADashboardValue

    private let title: String
    private let isRoot: Bool
    private let notice: AnyView?

    /// - Parameters:
    ///   - surroundings: what the editor this page belongs to knows that the form reads.
    ///   - isRoot: whether this is the dialog's own card, which has a visibility and a size.
    ///   - notice: what there is to say about the whole of it, over everything else.
    init(
        kind: DashboardConfigFormKind,
        value: Binding<HADashboardValue>,
        title: String,
        context: DashboardContext,
        surroundings: [String: HADashboardValue] = [:],
        isRoot: Bool = false,
        notice: AnyView? = nil
    ) {
        _value = value
        _model = StateObject(wrappedValue: DashboardConfigEditorModel(
            kind: kind,
            value: value.wrappedValue,
            context: context,
            surroundings: surroundings
        ))
        self.title = title
        self.isRoot = isRoot
        self.notice = notice
    }

    var body: some View {
        let words = context.strings.form.words
        ScrollView {
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.three) {
                notice
                DashboardConfigPreview(value: shown, kind: isOwnCard ? .card : editing.kind, grid: grid)
                DashboardConfigEditorContent(model: model, value: $value, isRoot: isRoot)
            }
            .padding(DesignSystem.Spaces.two)
        }
        .scrollDismissesKeyboard(.interactively)
        .haFormGround()
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    model.toggle(value)
                } label: {
                    Label(
                        words.text(editing.toggleKey(isYAML: model.isYAML)),
                        systemSymbol: model.isYAML ? .sliderHorizontal3 : .curlybraces
                    )
                }
                .disabled(!model.canToggle(value))
            }
        }
        .onChange(of: value) { changed in
            model.valueChanged(changed)
        }
        .onAppear {
            editing.hasProblem = model.yamlProblem != nil
        }
        .onChange(of: model.yamlProblem) { problem in
            editing.hasProblem = problem != nil
        }
        .onDisappear {
            // What could not be read is not part of the card, and goes with its page.
            if !isRoot {
                editing.hasProblem = false
            }
        }
        .task(id: model.statisticIds(of: value)) {
            await model.loadStatistics(model.statisticIds(of: value))
        }
    }

    /// A card inside another one is looked at by itself; a part of a card, in its card.
    private var isOwnCard: Bool {
        !isRoot && model.kind == .card
    }

    private var shown: HADashboardValue {
        isOwnCard ? value : editing.root
    }

    private var grid: DashboardConfigGridPlace? {
        isOwnCard ? nil : editing.grid
    }
}

#Preview {
    NavigationStack {
        DashboardConfigEditorPage(
            kind: .card,
            value: .constant(DashboardConfigPreviewCards.tile),
            title: "Tile card configuration",
            context: DashboardPanelsPreviewFixtures.context,
            isRoot: true
        )
    }
    .dashboardConfigPreview(DashboardConfigPreviewCards.tile)
}
