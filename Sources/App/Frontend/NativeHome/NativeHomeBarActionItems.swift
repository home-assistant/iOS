import Shared
import SwiftUI

#if !targetEnvironment(macCatalyst)
/// The bar's actions: those the page keeps in the bar are items of their own, as many as there is
/// room for, and the system puts the rest away in its overflow menu, the least needed first
/// (``NativeHomeBarAction/visibilityPriority``). The gathered ones are in that same menu from the
/// start, so that the bar never has two. Where the bars are in a column at the side, the system puts
/// its menu there, away from the other actions: the gathered ones are then in a menu of the page's own.
@available(iOS 27.0, *)
struct NativeHomeBarActionItems: ToolbarContent {
    let viewModel: NativeHomeViewModel
    /// What the bar offers, in its order.
    let actions: [NativeHomeBarAction]
    /// Which of the actions are in the menu whatever room the bar has.
    let gathered: [NativeHomeBarAction]
    /// Whether the system lays the bars out in a column at the side.
    let hasVerticalBar: Bool
    /// What the editor of the page on screen is called, when there is one.
    let editTitle: String?
    let onEdit: () -> Void

    var body: some ToolbarContent {
        ForEach(actions.filter { !gathered.contains($0) }) { action in
            ToolbarItem(placement: .topBarTrailing) {
                NativeHomeBarActionControl(
                    viewModel: viewModel,
                    action: action,
                    editTitle: editTitle,
                    onEdit: onEdit
                )
            }
            .visibilityPriority(action.visibilityPriority)
        }
        if !gathered.isEmpty, hasVerticalBar {
            ToolbarItem(placement: .topBarTrailing) {
                NativeHomeActionsMenu(
                    viewModel: viewModel,
                    actions: gathered,
                    editTitle: editTitle,
                    onEdit: onEdit,
                    showsConnecting: false
                )
            }
        } else if !gathered.isEmpty {
            ToolbarOverflowMenu {
                ForEach(gathered) { action in
                    NativeHomeBarActionControl(
                        viewModel: viewModel,
                        action: action,
                        editTitle: editTitle,
                        onEdit: onEdit
                    )
                }
            }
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
                    gathered: [.assist, .edit],
                    hasVerticalBar: false,
                    editTitle: "Edit overview",
                    onEdit: {}
                )
            }
    }
}
#endif
