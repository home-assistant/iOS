import SwiftUI

/// One of the bar's actions as a button of its own: its symbol in the bar, and its name for
/// assistive technologies and wherever the system lists it by name, as in the bar's overflow menu.
struct NativeHomeBarActionButton: View {
    let action: NativeHomeBarAction
    /// What the action is called: the editor's is the page's own ("Edit overview").
    let title: String
    let perform: () -> Void

    var body: some View {
        Button(action: perform) {
            Label {
                Text(title)
            } icon: {
                action.icon
            }
        }
        // A bar button is the colour of the bar's other glyphs, not the accent's.
        .tint(.primary)
    }
}

#Preview {
    NavigationStack {
        Color.clear
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    NativeHomeBarActionButton(action: .edit, title: "Edit overview", perform: {})
                }
                ToolbarItem(placement: .topBarTrailing) {
                    NativeHomeBarActionButton(action: .assist, title: "Assist", perform: {})
                }
            }
    }
}
