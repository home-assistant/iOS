import SwiftUI

/// The editors open in the inspector's column, on top of the one of the block in focus. The column
/// is part of the page's navigation, whose bar takes whatever a stack in it would show, so the
/// blocks inside a block are opened over each other here rather than pushed.
@MainActor
final class DashboardAutomationColumn: ObservableObject {
    struct Screen: Identifiable {
        let id = UUID()
        /// Made again whenever the column is drawn, so it shows its block as it is now.
        let editor: () -> AnyView
    }

    @Published private(set) var screens: [Screen] = []

    func open(_ editor: @escaping () -> some View) {
        screens.append(Screen { AnyView(editor()) })
    }

    func back() {
        _ = screens.popLast()
    }
}
