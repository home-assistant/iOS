import Shared
import SwiftUI

/// One of the bar's actions as what performs it, the same wherever it is: a button of the bar's own
/// or a row of a menu.
struct NativeHomeBarActionControl: View {
    let viewModel: NativeHomeViewModel
    let action: NativeHomeBarAction
    /// What the editor of the page on screen is called, when there is one.
    let editTitle: String?
    let onEdit: () -> Void

    var body: some View {
        switch action {
        case .add:
            NativeHomeAddMenu(viewModel: viewModel)
        case .search:
            NativeHomeBarActionButton(action: action, title: FrontendStrings.uiPanelLovelaceMenuSearchHomeAssistant) {
                viewModel.showSearch()
            }
        case .assist:
            NativeHomeBarActionButton(
                action: action,
                title: FrontendStrings.uiPanelLovelaceEditorActionEditorActionsAssist
            ) {
                viewModel.showAssist()
            }
        case .edit:
            NativeHomeBarActionButton(
                action: action,
                title: editTitle ?? L10n.editLabel,
                perform: onEdit
            )
        }
    }
}

#Preview {
    NavigationStack {
        Color.clear
            .toolbar {
                ToolbarItemGroup(placement: .topBarTrailing) {
                    ForEach(NativeHomeBarAction.allCases) { action in
                        NativeHomeBarActionControl(
                            viewModel: NativeHomeViewModel(server: ServerFixture.standard),
                            action: action,
                            editTitle: "Edit overview",
                            onEdit: {}
                        )
                    }
                }
            }
    }
}
