import Shared
import SwiftUI
import WidgetKit

/// Keeps the app-wide entity tile behaviors in the settings store, and redraws every widget when
/// they change so tiles left on "Default" pick the new behavior up straight away.
final class WidgetTileActionDefaultsViewModel: ObservableObject {
    @Published var defaults: WidgetTileActionDefaults {
        didSet {
            guard defaults != oldValue else { return }
            store.widgetTileActionDefaults = defaults
            reloadWidgets()
        }
    }

    private let store: SettingsStore
    private let reloadWidgets: () -> Void

    init(
        store: SettingsStore = Current.settingsStore,
        reloadWidgets: @escaping () -> Void = { WidgetCenter.shared.reloadAllTimelines() }
    ) {
        self.store = store
        self.reloadWidgets = reloadWidgets
        self.defaults = store.widgetTileActionDefaults
    }
}

/// What entity tiles on every widget — custom, entities, commonly used — do when their item is left
/// on "Default": one behavior for the icon and one for the rest of the tile.
struct WidgetTileActionDefaultsSection: View {
    @StateObject private var viewModel = WidgetTileActionDefaultsViewModel()

    var body: some View {
        Section {
            // The same order and look as an item's own pickers on the customization screen.
            picker(title: L10n.MagicItem.Action.tapBehavior, selection: $viewModel.defaults.tapAction)
            picker(title: L10n.MagicItem.Action.iconTapBehavior, selection: $viewModel.defaults.iconAction)
        } header: {
            Text(verbatim: L10n.Settings.Widgets.TileActions.title)
        } footer: {
            Text(verbatim: L10n.Settings.Widgets.TileActions.footer)
        }
    }

    private func picker(title: String, selection: Binding<ItemAction>) -> some View {
        HStack {
            Text(verbatim: title)
            Spacer()
            Menu {
                WidgetTileActionMenuItems(selection: selection)
            } label: {
                Text(selection.wrappedValue.name)
            }
        }
    }
}

/// One entry per behavior that can be picked for every entity tile, the picked one checked.
struct WidgetTileActionMenuItems: View {
    @Binding var selection: ItemAction

    var body: some View {
        ForEach(WidgetTileActionDefaults.offeredActions, id: \.id) { action in
            Button {
                selection = action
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
