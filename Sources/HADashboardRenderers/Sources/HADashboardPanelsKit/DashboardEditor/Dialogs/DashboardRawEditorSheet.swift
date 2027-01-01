import HADashboardRuntimeKit
import HADashboardUIKit
import SwiftUI

/// The configuration of the whole dashboard as YAML (`hui-editor`). It is saved as one edit, which can
/// be undone, and stays open afterwards. What was written is never replaced without being asked.
struct DashboardRawEditorSheet: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject private var session: DashboardEditSession
    @State private var text: String
    /// The text of what the dashboard is, which the one that is written is compared with.
    @State private var saved: String
    /// The configuration that was last given to the dashboard from here.
    @State private var sent: HADashboardValue?
    @State private var question: DashboardRawEditorQuestion?
    @State private var isSaving = false

    private let model: DashboardEditorModel

    init(model: DashboardEditorModel) {
        let text = DashboardRawConfiguration.text(of: model.document.raw)
        self.model = model
        self.session = model.session
        _text = State(initialValue: text)
        _saved = State(initialValue: text)
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                DashboardEditorSaveBanner(state: session.saveState)
                    .padding(DesignSystem.Spaces.one)
                Text(words.text("raw_editor.\(isDirty ? "unsaved_changes" : "saved")"))
                    .haFont(.footnote)
                    .haTextStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, DesignSystem.Spaces.two)
                    .padding(.bottom, DesignSystem.Spaces.one)
                Divider()
                HACodeEditor(label: model.strings.configuration, text: $text)
                    .disabled(isSaving)
            }
            .navigationTitle(words.text("raw_editor.header"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    CloseButton {
                        if isDirty {
                            question = .leave
                        } else {
                            dismiss()
                        }
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    ConfirmButton(words.text("raw_editor.save")) {
                        save(losingComments: false)
                    }
                    .disabled(!isDirty || isSaving)
                }
            }
        }
        .haSoftTopEdge()
        .interactiveDismissDisabled(isDirty || isSaving)
        .onChange(of: session.document) { document in
            // It is another one than was written: somebody else's was taken instead, as was asked for.
            if document.raw != sent {
                sent = nil
                saved = DashboardRawConfiguration.text(of: document.raw)
                text = saved
            }
        }
        .onChange(of: session.saveState) { state in
            // It may be stored after all, from the banner.
            if state == .saved, let sent, case .success(sent) = DashboardRawConfiguration.result(of: text) {
                saved = text
            }
        }
        .alert(title, isPresented: isAsking, presenting: question, actions: buttons) { question in
            Text(message(question))
        }
    }

    private var words: DashboardFrontendWords {
        context.strings.form.words
    }

    private var isDirty: Bool {
        text != saved
    }

    // MARK: Questions

    private var isAsking: Binding<Bool> {
        Binding(
            get: { question != nil },
            set: {
                if !$0 {
                    question = nil
                }
            }
        )
    }

    private var title: String {
        switch question {
        case .leave: model.strings.unsavedChanges
        case .reset: words.text("raw_editor.confirm_reset_config_title")
        default: words.text("raw_editor.header")
        }
    }

    private func message(_ question: DashboardRawEditorQuestion) -> String {
        switch question {
        case .leave: words.text("raw_editor.confirm_unsaved_changes")
        case .reset: words.text("raw_editor.confirm_reset_config_text")
        case .comments: words.text("raw_editor.confirm_unsaved_comments")
        case let .problem(problem): problem
        case .resources: words.text("raw_editor.resources_moved")
        }
    }

    @ViewBuilder
    private func buttons(_ question: DashboardRawEditorQuestion) -> some View {
        switch question {
        case .leave:
            Button(model.strings.leave, role: .destructive) {
                dismiss()
            }
            Button(model.strings.stay, role: .cancel) {}
        case .reset:
            Button(words.text("ui.common.reset"), role: .destructive) {
                Task {
                    await reset()
                }
            }
            Button(model.strings.cancel, role: .cancel) {}
        case .comments:
            Button(model.strings.ok) {
                save(losingComments: true)
            }
            Button(model.strings.cancel, role: .cancel) {}
        case .problem, .resources:
            Button(model.strings.ok, role: .cancel) {}
        }
    }

    // MARK: Saving

    private func save(losingComments: Bool) {
        switch DashboardRawConfiguration.result(of: text) {
        case .failure(.empty):
            question = .reset
        case let .failure(.yaml(problem)):
            question = .problem(problem)
        case let .failure(.invalid(problem)):
            question = .problem(words.text("raw_editor.error_invalid_config", ["error": problem]))
        case .success where !losingComments && DashboardRawConfiguration.hasComments(text):
            question = .comments
        case let .success(configuration):
            Task {
                await store(configuration)
            }
        }
    }

    private func store(_ configuration: HADashboardValue) async {
        isSaving = true
        let written = text
        sent = configuration
        await session.replace(with: configuration)
        isSaving = false
        switch session.saveState {
        case .saved, .saving:
            saved = written
            if DashboardRawConfiguration.namesResources(configuration) {
                question = .resources
            }
        case let .failed(problem):
            question = .problem(words.text("raw_editor.error_save_yaml", ["error": problem ?? ""]))
        case .changedElsewhere:
            // The banner over the text asks which of the two to keep.
            break
        }
    }

    private func reset() async {
        isSaving = true
        await session.reset()
        isSaving = false
        switch session.saveState {
        case let .failed(problem):
            question = .problem(words.text("raw_editor.error_save_yaml", ["error": problem ?? ""]))
        case .changedElsewhere:
            break
        case .saved, .saving:
            dismiss()
        }
    }
}

#Preview {
    DashboardRawEditorSheet(model: DashboardEditorDemoFixtures.model())
        .dashboardEditorPreview()
}
