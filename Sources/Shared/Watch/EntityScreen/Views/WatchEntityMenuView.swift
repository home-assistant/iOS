import SwiftUI

/// A list of choices: modes, sources, the options of a select, what is behind "…".
public struct WatchEntityMenuView: View {
    let menu: WatchEntityMenu
    let onAction: (WatchEntityAction) -> Void

    public init(menu: WatchEntityMenu, onAction: @escaping (WatchEntityAction) -> Void) {
        self.menu = menu
        self.onAction = onAction
    }

    public var body: some View {
        List(menu.items) { item in
            WatchEntityMenuRow(item: item, onAction: onAction)
        }
    }
}

#Preview {
    WatchEntityMenuView(
        menu: .init(title: "Mode", items: [
            .init(id: "heat", title: "Heat", isSelected: true, action: .refresh),
            .init(id: "cool", title: "Cool", action: .refresh),
        ]),
        onAction: { _ in }
    )
}
