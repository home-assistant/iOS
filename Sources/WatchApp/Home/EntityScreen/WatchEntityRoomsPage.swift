import Shared
import SwiftUI

/// The rooms a vacuum can be sent to, read through the iPhone as before.
struct WatchEntityRoomsPage: View {
    @StateObject private var viewModel: WatchVacuumControlsViewModel

    init(entityId: String, serverId: String) {
        let item = MagicItem(id: entityId, serverId: serverId, type: .entity)
        self._viewModel = .init(wrappedValue: WatchVacuumControlsViewModel(
            item: item,
            itemInfo: .init(id: item.serverUniqueId, name: "", iconName: "")
        ))
    }

    var body: some View {
        WatchVacuumCleanAreasView(viewModel: viewModel)
            .onAppear { viewModel.startStateUpdates() }
            .onDisappear { viewModel.stopStateUpdates() }
    }
}

#Preview {
    NavigationStack {
        WatchEntityRoomsPage(entityId: "vacuum.downstairs", serverId: "1")
    }
}
