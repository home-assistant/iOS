import CarPlay
import Shared

/// A row of a dashboard page and the items it shows, which redraws only what changed.
@MainActor
final class CarPlayDashboardRow {
    enum Style {
        /// Several items side by side, over as many lines as they need.
        case elements
        /// One item to a row, for before iOS 26.
        case line

        static var available: Style {
            guard #available(iOS 26.0, *) else { return .line }
            return .elements
        }

        /// How many items CarPlay shows in one row.
        var maximumSize: Int {
            switch self {
            case .elements: Int(CPMaximumNumberOfGridImages)
            case .line: 1
            }
        }
    }

    typealias Select = (_ item: CarPlayDashboardItem, _ completion: @escaping () -> Void) -> Void

    private(set) var items: [CarPlayDashboardItem]
    let listItem: any CPListTemplateItem

    private let cameras: CarPlayDashboardCameras
    /// The element of each item, kept to be used again while the item doesn't change.
    private var elements: [NSObject] = []

    init(
        items: [CarPlayDashboardItem],
        style: Style = .available,
        cameras: CarPlayDashboardCameras,
        onSelect: @escaping Select
    ) {
        self.items = items
        self.cameras = cameras
        guard #available(iOS 26.0, *), style == .elements else {
            let line = CPListItem(text: nil, detailText: nil)
            self.listItem = line
            draw(line)
            line.handler = { [weak self] _, completion in
                self?.select(at: 0, onSelect, completion)
            }
            return
        }
        let elements = items.map { Self.element(for: $0, cameras: cameras) }
        self.elements = elements
        let row = Self.imageRow(elements)
        self.listItem = row
        row.listImageRowHandler = { [weak self] _, index, completion in
            self?.select(at: index, onSelect, completion)
        }
    }

    /// Shows the items as they are now.
    ///
    /// - Parameter isOutdated: whether an item has to be drawn again although it didn't change.
    func update(_ items: [CarPlayDashboardItem], redrawing isOutdated: (CarPlayDashboardItem) -> Bool = { _ in
        false
    }) {
        let changed = items.indices.filter { items[$0] != self.items[$0] || isOutdated(items[$0]) }
        guard !changed.isEmpty else { return }
        self.items = items
        if let line = listItem as? CPListItem {
            draw(line)
        } else if #available(iOS 26.0, *), let row = listItem as? CPListImageRowItem {
            changed.forEach { elements[$0] = Self.element(for: items[$0], cameras: cameras) }
            row.elements = elements.compactMap { $0 as? CPListImageRowItemElement }
        }
    }

    /// The item is looked up when it is selected: what it does can change with its state.
    private func select(at index: Int, _ onSelect: Select, _ completion: @escaping () -> Void) {
        guard items.indices.contains(index) else { return completion() }
        onSelect(items[index], completion)
    }

    private func draw(_ line: CPListItem) {
        guard let item = items.first else { return }
        line.setText(item.title)
        line.setDetailText(item.subtitle)
        line.setImage(item.icon.carPlayIcon(color: item.color))
        line.accessoryType = item.opensScreen ? .disclosureIndicator : .none
    }

    @available(iOS 26.0, *)
    private static func imageRow(_ elements: [CPListImageRowItemElement]) -> CPListImageRowItem {
        if #available(iOS 26.4, *), let cards = elements as? [CPListImageRowItemCardElement] {
            return CPListImageRowItem(text: nil, cardElements: cards, allowsMultipleLines: true)
        }
        let tiles = elements.compactMap { $0 as? CPListImageRowItemCondensedElement }
        return CPListImageRowItem(text: nil, condensedElements: tiles, allowsMultipleLines: true)
    }

    @available(iOS 26.0, *)
    private static func element(
        for item: CarPlayDashboardItem,
        cameras: CarPlayDashboardCameras
    ) -> CPListImageRowItemElement {
        if #available(iOS 26.4, *), let camera = item.camera {
            return CarPlayCameraCard.element(
                for: camera,
                still: cameras.still(for: camera),
                isVideoSupported: cameras.isVideoSupported
            )
        }
        // Only what can be selected has its icon in a circle, as on the phone.
        let isSelectable = item.selection != .none
        return CPListImageRowItemCondensedElement(
            image: item.icon.carPlayIcon(color: item.color).carPlayCondensedElementImage(
                iconColor: item.color,
                hasBackground: isSelectable
            ),
            imageShape: isSelectable ? .circular : .roundedRectangle,
            title: item.title,
            subtitle: item.subtitle,
            accessorySymbolName: item.opensScreen ? "chevron.forward" : nil
        )
    }
}
