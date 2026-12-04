import Shared
import SwiftUI

/// One entry per behavior that can be picked for every entity tile, the picked one checked.
struct WidgetTileActionMenuItems: View {
    let selection: ItemAction
    let select: (ItemAction) -> Void

    var body: some View {
        ForEach(WidgetTileActionDefaults.offeredActions, id: \.id) { action in
            Button {
                select(action)
            } label: {
                if action == selection {
                    Label(action.name, systemSymbol: .checkmark)
                } else {
                    Text(action.name)
                }
            }
        }
    }
}

#Preview {
    List {
        WidgetTileActionMenuItems(selection: .toggle) { _ in }
    }
}
