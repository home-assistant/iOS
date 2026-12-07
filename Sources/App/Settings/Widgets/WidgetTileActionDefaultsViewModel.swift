import Shared
import WidgetKit

/// Keeps the app-wide entity tile behaviors in the settings store, and redraws every widget when
/// they change so tiles left on "Default" pick the new behavior up straight away.
///
/// Each picker writes only its own behavior into what is stored at that moment, so two settings
/// windows open at once never put back a behavior the other one changed.
@MainActor
final class WidgetTileActionDefaultsViewModel: ObservableObject {
    @Published private(set) var defaults: WidgetTileActionDefaults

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

    func set(_ field: WritableKeyPath<WidgetTileActionDefaults, ItemAction>, to action: ItemAction) {
        var latest = store.widgetTileActionDefaults
        if latest[keyPath: field] != action {
            latest[keyPath: field] = action
            store.widgetTileActionDefaults = latest
            reloadWidgets()
        }
        defaults = latest
    }

    /// Picks up what another window stored since this one last looked.
    func refresh() {
        defaults = store.widgetTileActionDefaults
    }
}
