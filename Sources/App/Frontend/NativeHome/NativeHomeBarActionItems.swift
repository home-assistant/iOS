import Shared
import SwiftUI

#if !targetEnvironment(macCatalyst)
/// The bar's actions, each an item of its own: as many as the bar has room for show, and the
/// system gathers the rest in its own overflow menu, the least needed first
/// (``NativeHomeBarAction/visibilityPriority``).
@available(iOS 27.0, *)
struct NativeHomeBarActionItems: ToolbarContent {
    let viewModel: NativeHomeViewModel
    let actions: [NativeHomeBarAction]
    /// What the editor of the page on screen is called, when there is one.
    let editTitle: String?
    let onEdit: () -> Void

    var body: some ToolbarContent {
        ForEach(actions) { action in
            ToolbarItem(placement: .topBarTrailing) {
                NativeHomeBarActionButton(action: action, title: title(of: action)) {
                    perform(action)
                }
            }
            .visibilityPriority(action.visibilityPriority)
        }
    }

    private func title(of action: NativeHomeBarAction) -> String {
        switch action {
        case .search: L10n.NativeHome.Menu.search
        case .assist: L10n.NativeHome.Menu.assist
        case .edit: editTitle ?? L10n.editLabel
        }
    }

    private func perform(_ action: NativeHomeBarAction) {
        switch action {
        case .search: viewModel.showSearch()
        case .assist: viewModel.showAssist()
        case .edit: onEdit()
        }
    }
}

@available(iOS 27.0, *)
#Preview {
    NavigationStack {
        Color.clear
            .navigationTitle("A page with a long name")
            .toolbar {
                NativeHomeBarActionItems(
                    viewModel: NativeHomeViewModel(server: ServerFixture.standard),
                    actions: NativeHomeBarAction.allCases,
                    editTitle: "Edit overview",
                    onEdit: {}
                )
            }
    }
}
#endif
