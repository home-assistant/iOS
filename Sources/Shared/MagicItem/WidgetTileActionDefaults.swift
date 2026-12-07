import Foundation

/// What an entity tile on any widget does when its item is left on "Default": what a tap on the
/// icon runs, and what a tap anywhere else on the tile runs.
///
/// `.default` keeps the app's own behavior — the icon controls the entity where it can and the rest
/// of the tile opens it. Anything else replaces that on every entity tile, on every widget, unless
/// the item picks its own behavior, and only where the entity can do it: "Toggle" on a sensor
/// keeps the sensor's own behavior.
public struct WidgetTileActionDefaults: Codable, Equatable {
    public var iconAction: ItemAction
    public var tapAction: ItemAction

    public init(iconAction: ItemAction = .default, tapAction: ItemAction = .default) {
        self.iconAction = iconAction
        self.tapAction = tapAction
    }

    /// The app's own behavior, with nothing replaced.
    public static let builtIn = WidgetTileActionDefaults()

    /// The behaviors that mean the same thing on every entity, and so can be picked for all of them
    /// at once. Everything else needs an address, an action or a pipeline of its own.
    public static let offeredActions: [ItemAction] = [
        .default,
        .moreInfoDialog,
        .toggle,
        .nothing,
    ]
}
