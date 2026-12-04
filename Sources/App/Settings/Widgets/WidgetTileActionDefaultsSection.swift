import Shared
import SwiftUI

/// What entity tiles on every widget — custom, entities, commonly used — do when their item is left
/// on "Default": one behavior for the icon and one for the rest of the tile.
struct WidgetTileActionDefaultsSection: View {
    @StateObject private var viewModel: WidgetTileActionDefaultsViewModel

    @MainActor
    init(viewModel: @escaping @MainActor () -> WidgetTileActionDefaultsViewModel = { .init() }) {
        _viewModel = StateObject(wrappedValue: viewModel())
    }

    var body: some View {
        Section {
            // The same order and look as an item's own pickers on the customization screen.
            picker(title: L10n.MagicItem.Action.tapBehavior, field: \.tapAction)
            picker(title: L10n.MagicItem.Action.iconTapBehavior, field: \.iconAction)
        } header: {
            Text(verbatim: L10n.Settings.Widgets.TileActions.title)
        } footer: {
            Text(verbatim: L10n.Settings.Widgets.TileActions.footer)
        }
        .onAppear {
            viewModel.refresh()
        }
    }

    private func picker(
        title: String,
        field: WritableKeyPath<WidgetTileActionDefaults, ItemAction>
    ) -> some View {
        let selection = viewModel.defaults[keyPath: field]
        return HStack {
            Text(verbatim: title)
            Spacer()
            Menu {
                WidgetTileActionMenuItems(selection: selection) { action in
                    viewModel.set(field, to: action)
                }
            } label: {
                Text(selection.name)
            }
            .accessibilityLabel(title)
            .accessibilityValue(selection.name)
        }
    }
}

#Preview {
    List {
        WidgetTileActionDefaultsSection()
    }
}
