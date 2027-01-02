import Foundation

/// A list of choices an entity's screen opens: its modes, its sources, what is behind "…".
public struct WatchEntityMenu: Equatable {
    public struct Item: Equatable, Identifiable {
        public var id: String
        public var title: String
        /// The current value of a setting, under its name.
        public var value: String?
        public var icon: MaterialDesignIcons?
        public var isSelected: Bool
        public var action: WatchEntityAction

        public init(
            id: String,
            title: String,
            value: String? = nil,
            icon: MaterialDesignIcons? = nil,
            isSelected: Bool = false,
            action: WatchEntityAction
        ) {
            self.id = id
            self.title = title
            self.value = value
            self.icon = icon
            self.isSelected = isSelected
            self.action = action
        }
    }

    public var title: String
    public var items: [Item]

    public init(title: String, items: [Item]) {
        self.title = title
        self.items = items
    }
}
