import HADashboardUIKit
import HAKit
import SwiftUI

/// Setting an entity's state in the developer tools (`tools-state-sidebar`'s Set state), in a
/// sheet's stack: what it does and does not do, the state it has now, the state to set and the
/// attributes to set with it as YAML, and at the bottom Refresh (the form goes back to what the
/// entity is) and Set state. The sheet stays open so a state can be set again; leaving it with a
/// state not yet set asks first, as the frontend does. Opened for no entity in particular, it
/// starts with a field to pick one.
struct DashboardToolsSetStateView<Host: DashboardSystemPagesHost>: View {
    @Environment(\.haRadii) private var radii
    @Environment(\.dashboardSystemPagesStrings) private var pagesStrings
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var host: Host
    @ObservedObject private var states: DashboardStateStore
    @State private var draft: ToolsSetStateDraft
    /// What the form was loaded with or last set, which the draft is compared with.
    @State private var baseline: ToolsSetStateDraft
    @State private var isSaving = false
    @State private var failure: String?
    @State private var discarding: Discard?
    /// Whether the entity is picked here rather than given.
    private let picksEntity: Bool

    /// What leaving the form's changes behind is for.
    private enum Discard {
        case close
        case refresh
    }

    /// - Parameters:
    ///   - entityId: The entity whose state is set; `nil` to have it picked.
    ///   - failure: What is said to have gone wrong on opening, for previews and tests.
    init(host: Host, entityId: String?, failure: String? = nil) {
        self.host = host
        self.states = host.context.states
        self.picksEntity = entityId == nil
        let entityId = entityId ?? ""
        let draft = Self.draft(of: host.context.states.entity(entityId), entityId: entityId)
        self._draft = State(initialValue: draft)
        self._baseline = State(initialValue: draft)
        self._failure = State(initialValue: failure)
    }

    private var strings: SystemPagesToolsStrings {
        pagesStrings.tools
    }

    private var entityId: String {
        draft.entityId
    }

    private var isDirty: Bool {
        draft != baseline
    }

    /// The entity picked; the form is loaded with what it is now, as the frontend does.
    private var pickedEntity: Binding<HADashboardValue?> {
        Binding(
            get: { entityId.isEmpty ? nil : .string(entityId) },
            set: { value in
                let picked = value?.stringValue ?? ""
                draft = Self.draft(of: states.entity(picked), entityId: picked)
                baseline = draft
                failure = nil
            }
        )
    }

    var body: some View {
        let entity = states.entity(entityId)
        ScrollView {
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
                HAAlertView("\(strings.statesDescription1) \(strings.statesDescription2)", alertType: .info)
                if let failure {
                    HAAlertView(failure, alertType: .error)
                }
                if picksEntity {
                    DashboardSelectorView(
                        selector: .entity(HADashboardEntitySelector()),
                        value: pickedEntity,
                        label: strings.statesEntity,
                        isRequired: true
                    )
                    .environmentObject(host.context)
                }
                if let entity {
                    VStack(alignment: .leading, spacing: DesignSystem.Spaces.one) {
                        current(strings.statesCurrentState) {
                            HACodeText(entity.state)
                        }
                        current(strings.statesLastChanged) {
                            Text(format(entity.lastChanged))
                        }
                        current(strings.statesLastUpdated) {
                            Text(format(entity.lastUpdated))
                        }
                    }
                }
                HAInput(label: strings.statesState, text: $draft.state, isRequired: true, keepsCase: true)
                Text(strings.statesStateAttributes)
                    .haFont(.footnote)
                    .haTextStyle(.secondary)
                TextEditor(text: $draft.attributesYAML)
                    .haFont(.footnote.monospaced())
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.never)
                    .frame(minHeight: 160)
                    .padding(DesignSystem.Spaces.one)
                    .haCodeEditorSurface(otherwise: Color(uiColor: .secondarySystemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: radii(DesignSystem.CornerRadius.one)))
                    .overlay(alignment: .bottomLeading) {
                        if !draft.isValid {
                            Rectangle()
                                .fill(Color.haErrorColor)
                                .frame(height: 2)
                        }
                    }
                    .accessibilityLabel(strings.statesStateAttributes)
            }
            .padding(DesignSystem.Spaces.two)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .scrollDismissesKeyboard(.interactively)
        .dashboardBottomButtons {
            HStack(spacing: DesignSystem.Spaces.two) {
                Button {
                    leave(for: .refresh)
                } label: {
                    Label(strings.refresh, systemSymbol: .arrowClockwise)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.secondaryButton)
                .confirmationDialog(
                    strings.statesDiscardTitle,
                    isPresented: isAsking(before: .refresh),
                    titleVisibility: .visible
                ) {
                    discardChoices(for: .refresh)
                } message: {
                    Text(strings.statesDiscardText)
                }
                Button {
                    Task {
                        await setState()
                    }
                } label: {
                    HStack {
                        if isSaving {
                            ProgressView()
                        }
                        Text(strings.statesSetState)
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.primaryButton)
                .disabled(entityId.isEmpty || !draft.isValid || isSaving)
            }
        }
        .navigationTitle(strings.statesSetState)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                CloseButton {
                    leave(for: .close)
                }
                .confirmationDialog(
                    strings.statesDiscardTitle,
                    isPresented: isAsking(before: .close),
                    titleVisibility: .visible
                ) {
                    discardChoices(for: .close)
                } message: {
                    Text(strings.statesDiscardText)
                }
            }
            ToolbarItem(placement: .principal) {
                VStack(spacing: 0) {
                    Text(strings.statesSetState)
                        .haFont(.headline)
                    if !entityId.isEmpty {
                        Text(entityId)
                            .haFont(.caption)
                            .haTextStyle(.secondary)
                    }
                }
            }
        }
        .interactiveDismissDisabled(isDirty)
    }

    private func current(_ label: String, @ViewBuilder value: () -> some View) -> some View {
        HStack(alignment: .firstTextBaseline) {
            Text(label)
                .haTextStyle(.secondary)
            Spacer(minLength: DesignSystem.Spaces.one)
            value()
        }
        .haFont(.subheadline)
    }

    private func format(_ date: Date) -> String {
        host.context.presenter.dateTimeWithSecondsText(date)
    }

    /// The form as the entity is now: its state, and its attributes as YAML.
    private static func draft(of entity: HAEntity?, entityId: String) -> ToolsSetStateDraft {
        let attributes = HADashboardValue(any: entity?.attributes.dictionary ?? [:])
        return ToolsSetStateDraft(
            entityId: entityId,
            state: entity?.state ?? "",
            attributesYAML: attributes.objectValue?.isEmpty == false ? attributes.displayText : ""
        )
    }

    /// Leaves the form's changes, asking first when there are any.
    private func leave(for reason: Discard) {
        if isDirty {
            discarding = reason
        } else {
            discard(for: reason)
        }
    }

    /// Whether the question is asked by the button that leaves for this reason.
    private func isAsking(before reason: Discard) -> Binding<Bool> {
        Binding(get: { discarding == reason }, set: { isAsking in
            if !isAsking, discarding == reason {
                discarding = nil
            }
        })
    }

    @ViewBuilder
    private func discardChoices(for reason: Discard) -> some View {
        Button(strings.leave, role: .destructive) {
            discard(for: reason)
        }
        Button(strings.stay, role: .cancel) {}
    }

    private func discard(for reason: Discard) {
        switch reason {
        case .close:
            dismiss()
        case .refresh:
            draft = Self.draft(of: states.entity(entityId), entityId: entityId)
            baseline = draft
            failure = nil
        }
    }

    /// `POST /api/states/<entity_id>` with the state and the attributes. What was sent is what
    /// the form is compared with from then on, so edits made meanwhile stay unsaved.
    private func setState() async {
        guard let request = draft.request else {
            return
        }
        let submitted = draft
        failure = nil
        isSaving = true
        defer { isSaving = false }
        switch await host.systemPages(request) {
        case .success:
            baseline = submitted
        case let .failure(error):
            failure = error.message ?? strings.statesSetFailed
        }
    }
}

#Preview {
    NavigationStack {
        DashboardToolsSetStateView(host: DashboardSystemPagesPreviewHost(), entityId: "light.ceiling")
    }
}
