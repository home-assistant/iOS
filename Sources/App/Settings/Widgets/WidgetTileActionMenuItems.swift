import Shared
import SwiftUI

/// One entry per behavior that can be picked for every entity tile, the picked one checked.
struct WidgetTileActionMenuItems: View {
    @ObservedObject var viewModel: WidgetTileActionDefaultsViewModel
    let field: WritableKeyPath<WidgetTileActionDefaults, ItemAction>

    var body: some View {
        ForEach(WidgetTileActionDefaults.offeredActions, id: \.id) { action in
            Button {
                viewModel.set(field, to: action)
            } label: {
                if action == viewModel.defaults[keyPath: field] {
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
        WidgetTileActionMenuItems(viewModel: .init(), field: \.tapAction)
    }
}
