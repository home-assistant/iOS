import HADashboardRuntimeKit
import HADashboardUIKit
import SwiftUI

/// Asks what the dashboard editor asks before it does something (`showConfirmationDialog`,
/// `showPromptDialog` and `hui-dialog-edit-lovelace` in the frontend).
struct DashboardEditorQuestions: ViewModifier {
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject var model: DashboardEditorModel
    /// What is typed as the answer, where something is.
    @State private var answer = ""

    /// The user leaves although the server does not have everything.
    let onLeave: () -> Void

    func body(content: Content) -> some View {
        content
            .onChange(of: model.question) { question in
                switch question {
                case .title: answer = model.document.title ?? ""
                case let .changePosition(path): answer = path.index.map { String($0 + 1) } ?? ""
                default: break
                }
            }
            .alert(
                title(of: model.question),
                isPresented: Binding(
                    get: { model.question != nil },
                    set: {
                        if !$0 {
                            model.question = nil
                        }
                    }
                ),
                presenting: model.question,
                actions: buttons
            ) { question in
                Text(text(of: question))
            }
    }

    @ViewBuilder
    private func buttons(_ question: DashboardEditorQuestion) -> some View {
        let strings = model.strings
        switch question {
        case let .deleteSection(path):
            Button(strings.delete, role: .destructive) {
                model.confirmDelete(path)
            }
            Button(strings.cancel, role: .cancel) {}
        case let .deleteView(index):
            Button(strings.delete, role: .destructive) {
                model.confirmDeleteView(index)
            }
            Button(strings.cancel, role: .cancel) {}
        case .title:
            TextField(strings.title, text: $answer)
            Button(strings.save) {
                model.setTitle(answer)
            }
            Button(strings.cancel, role: .cancel) {}
        case let .changePosition(path):
            TextField(strings.changePosition, text: $answer)
                .keyboardType(.numberPad)
            Button(strings.ok) {
                model.changePosition(ofCard: path, to: answer)
            }
            Button(strings.cancel, role: .cancel) {}
        case let .convertToManual(path):
            Button(strings.convertToManualConfirm) {
                let section = (try? model.document.value(at: path)).flatMap { $0 }
                model.convertToManual(path, as: section.flatMap(DashboardSectionGenerator(context: context).written))
            }
            Button(strings.cancel, role: .cancel) {}
        case .cannotMoveToStrategy, .cannotMoveSection, .cannotMoveViewToStrategy:
            Button(strings.ok, role: .cancel) {}
        case .leave:
            Button(strings.leave, role: .destructive, action: onLeave)
            Button(strings.stay, role: .cancel) {}
        }
    }

    private func title(of question: DashboardEditorQuestion?) -> String {
        let strings = model.strings
        return switch question {
        case .deleteSection: strings.deleteSection
        case .deleteView: strings.deleteView
        case .title: strings.titleHeader
        case .changePosition: strings.changePosition
        case .convertToManual: strings.convertToManual
        case .cannotMoveToStrategy, .cannotMoveViewToStrategy: strings.moveCardStrategyTitle
        case .cannotMoveSection: strings.moveSectionErrorTitle
        case .leave: strings.unsavedChanges
        case nil: ""
        }
    }

    private func text(of question: DashboardEditorQuestion) -> String {
        let strings = model.strings
        return switch question {
        case .deleteSection: strings.deleteSectionText
        case let .deleteView(index): model.deleteViewText(index)
        case .title: strings.titleExplanation
        case .changePosition: strings.changePositionText
        case .convertToManual: strings.convertToManualText
        case .cannotMoveToStrategy: strings.moveCardStrategyText
        case .cannotMoveSection: strings.moveSectionErrorText
        case .cannotMoveViewToStrategy: strings.moveViewToStrategy
        case .leave: strings.leaveExplanation
        }
    }
}
