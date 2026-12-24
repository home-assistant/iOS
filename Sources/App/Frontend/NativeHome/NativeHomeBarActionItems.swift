import Shared
import SwiftUI

#if !targetEnvironment(macCatalyst)
/// The bar's actions: those the page keeps in the bar are items of their own, as many as there is
/// room for, and the system puts the rest away in its overflow menu, the least needed first
/// (``NativeHomeBarAction/visibilityPriority``). The gathered ones are in that same menu from the
/// start, so that the bar never has two.
@available(iOS 27.0, *)
struct NativeHomeBarActionItems: ToolbarContent {
    let viewModel: NativeHomeViewModel
    /// What the bar offers, in its order.
    let actions: [NativeHomeBarAction]
    /// Which of the actions are in the menu whatever room the bar has.
    let gathered: [NativeHomeBarAction]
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
        if !gathered.isEmpty {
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
                    editTitle: "Edit overview",
                    onEdit: {}
                )
            }
    }
}
#endif
