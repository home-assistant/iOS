#if !os(macOS)
import Foundation
import HAKit
import Shared

/// Turns a view of a dashboard into what the car shows of it: groups of items with an icon, a name
/// and a state.
///
/// A card that is about entities is shown as those entities, whatever it draws on a phone. A card
/// there is no such reading of (a map, a web page, a picture, a text to read) is left out: it has
/// no place on a car's screen.
@MainActor
struct CarPlayDashboardContentBuilder {
    /// The car's list is one column, which is what a view's conditions are told.
    private static let viewColumns = 1
    /// How many favorites the home shows in the car: more of them push its summaries and areas off the screen.
    static let maximumFavorites = 4

    let serverId: String
    let context: DashboardContext
    /// The page the view is on, which its relative links start from.
    let page: CarPlayDashboardPage
    /// Whether an address belongs to one of the user's dashboards.
    let isDashboard: (String) -> Bool
    /// Whether there is something to control on the page a summary of the home opens.
    let isActionable: (HomeSummary) -> Bool

    private var sections: [CarPlayDashboardSection] = []
    private var current = CarPlayDashboardSection()
    /// Where the card being read is on the page, which tells apart two cards of the same entity.
    private var position = ""
    /// Whether the group being filled is the favorites the home's overview starts with.
    private var isFavorites = false
    /// How many items there are so far of each entity in each place.
    private var placeCounts: [String: Int] = [:]
    private let conditions: HADashboardConditionContext

    init(
        serverId: String,
        context: DashboardContext,
        page: CarPlayDashboardPage,
        isDashboard: @escaping (String) -> Bool,
        isActionable: @escaping (HomeSummary) -> Bool
    ) {
        self.serverId = serverId
        self.isActionable = isActionable
        self.context = context
        self.page = page
        self.isDashboard = isDashboard
        self.conditions = context.conditionContext(viewColumns: Self.viewColumns)
    }

    static func sections(
        of view: HADashboardView,
        on page: CarPlayDashboardPage,
        serverId: String,
        context: DashboardContext,
        isDashboard: @escaping (String) -> Bool,
        isActionable: @escaping (HomeSummary) -> Bool
    ) -> [CarPlayDashboardSection] {
        var builder = CarPlayDashboardContentBuilder(
            serverId: serverId,
            context: context,
            page: page,
            isDashboard: isDashboard,
            isActionable: isActionable
        )
        builder.add(view)
        return builder.sections
    }

    // MARK: - Walking the view

    private mutating func add(_ view: HADashboardView) {
        for badge in view.badges where !badge.isDisabled && badge.visibility.areMet(in: conditions) {
            position = "badge/\(badge.id)"
            guard case let .entity(badge) = badge.content else { continue }
            addEntity(
                badge.entity,
                name: badge.label,
                state: badge.content,
                icon: badge.icon,
                color: badge.color,
                action: badge.tapAction
            )
        }
        close()
        position = "view"
        add(view.cards)
        close()
        for (index, section) in view.sections.enumerated() {
            add(section, position: "\(index)")
        }
    }

    private mutating func add(_ section: HADashboardSection, position: String) {
        guard !section.isDisabled, section.visibility.areMet(in: conditions) else { return }
        close()
        self.position = position
        add(section.cards)
        close()
        for (index, child) in section.sections.enumerated() {
            add(child, position: "\(position).\(index)")
        }
    }

    private mutating func add(_ cards: [HADashboardCard]) {
        let parent = position
        for card in cards where !card.isDisabled && isVisible(card) {
            position = "\(parent)/\(card.id)"
            add(card)
        }
        position = parent
    }

    private func isVisible(_ card: HADashboardCard) -> Bool {
        // Without a header, CarPlay animates the whole section when one of its items is tapped.
        isFavoritesHeading(card) || card.visibility.areMet(in: conditions)
    }

    /// The home names its favorites only on large screens, unlike any other of its groups.
    private func isFavoritesHeading(_ card: HADashboardCard) -> Bool {
        guard isHome, case .heading = card.content else { return false }
        return !card.visibility.areMet(in: conditions)
    }

    /// Ends the group being filled, keeping it when it has something in it.
    private mutating func close() {
        if isFavorites {
            current.items = Array(current.items.prefix(Self.maximumFavorites))
        }
        if !current.items.isEmpty {
            sections.append(current)
        }
        current = CarPlayDashboardSection()
        isFavorites = false
    }

    private mutating func open(title: String?) {
        guard let title, !title.isEmpty else { return }
        close()
        current.title = title
    }

    // MARK: - Cards

    private mutating func add(_ card: HADashboardCard) {
        switch card.content {
        case let .heading(heading):
            open(title: heading.heading)
            isFavorites = page == .home(viewPath: NativeHomePath.overview) && isFavoritesHeading(card)
        case let .tile(tile):
            // The home dashboard lists the weather among its summaries.
            guard !isHome || DashboardEntityState.domain(of: tile.entity) != Domain.weather.rawValue else { return }
            addEntity(
                tile.entity,
                name: tile.primary,
                state: tile.secondary,
                icon: tile.icon,
                color: tile.color,
                action: tile.tapAction
            )
        case let .area(area):
            add(area)
        case let .homeSummary(summary):
            add(summary)
        case let .shortcut(shortcut):
            add(shortcut)
        case let .button(button):
            add(button)
        case let .conditional(conditional):
            if conditional.conditions.areMet(in: conditions) {
                add([conditional.card])
            }
        case let .verticalStack(stack), let .horizontalStack(stack), let .grid(stack):
            open(title: stack.title)
            add(stack.cards)
        case let .entities(entities):
            open(title: entities.title)
            entities.rows.forEach { add($0) }
        case let .glance(glance):
            open(title: glance.title)
            for row in glance.entities {
                addEntity(row.entity, name: row.name, icon: row.icon, color: row.color, action: row.tapAction)
            }
        case let .toggleGroup(group):
            open(title: group.title)
            group.entities.forEach { addEntity($0, color: group.color) }
        case let .pictureGlance(glance):
            open(title: glance.title)
            if let camera = glance.cameraImage {
                addEntity(camera)
            }
            glance.entities.forEach { addEntity($0.entity, name: $0.name, icon: $0.icon) }
        case let .historyGraph(graph):
            open(title: graph.title)
            graph.entities.forEach { addEntity($0.entity) }
        case let .entity(card):
            addEntity(card.entity, name: card.name, icon: card.icon, color: card.color, action: card.tapAction)
        case let .sensor(card):
            addEntity(card.entity, name: card.name, icon: card.icon, color: card.color)
        case let .gauge(card):
            addEntity(card.entity, name: card.name, action: card.tapAction)
        case let .light(card):
            // The card's bulb toggles the light, which is what a tap on it is for in a car.
            addEntity(card.entity, name: card.name, icon: card.icon)
        case let .thermostat(card):
            addEntity(card.entity, name: card.name)
        case let .humidifier(card):
            addEntity(card.entity, name: card.name)
        case let .weatherForecast(card):
            addEntity(card.entity, name: card.name)
        case let .mediaControl(card):
            addEntity(card.entity, name: card.name)
        case let .alarmPanel(card):
            addEntity(card.entity, name: card.name)
        case let .plantStatus(card):
            addEntity(card.entity, name: card.name)
        case let .statistic(card):
            addEntity(card.entity, name: card.name, icon: card.icon)
        case let .alert(card):
            addEntity(card.entity, name: card.name, icon: card.icon, action: card.tapAction)
        case let .pictureEntity(card):
            addEntity(card.entity, name: card.name, action: card.tapAction)
        case .repairs, .updates, .discoveredDevices, .markdown, .emptyState, .clock, .picture,
             .logbook, .calendar, .date, .distribution, .energy, .entityFilter, .error, .iframe, .map,
             .pictureElements, .statisticsGraph, .timerList, .todoList, .starting, .recoveryMode, .unknown:
            break
        }
    }

    private mutating func add(_ card: HADashboardAreaCard) {
        let area = context.hass.area(card.area)
        guard let name = card.name ?? area?.name else { return }
        let readings: [String] = card.sensorClasses.compactMap { sensorClass in
            let entityId = switch sensorClass {
            case "temperature": area?.temperatureEntityId
            case "humidity": area?.humidityEntityId
            default: String?.none
            }
            return entityId.flatMap(context.states.entity).map(context.presenter.stateText)
        }
        append(
            icon: icon(named: area?.icon, fallback: .textureBoxIcon),
            color: CarPlayDashboardColor.color(named: card.color) ?? .haPrimary,
            title: name,
            subtitle: readings.isEmpty ? nil : readings.joined(separator: DashboardEntityPresenter.separator),
            action: card.tapAction
        )
    }

    private var isHome: Bool {
        if case .home = page { true } else { false }
    }

    private mutating func add(_ card: HADashboardHomeSummaryCard) {
        // A summary that leads to nothing the driver can act on only distracts.
        guard isActionable(card.summary) else { return }
        let status = context.summaries.status(of: card) { context.states.state($0) }
        append(
            icon: icon(named: card.summary.icon, fallback: .helpCircleOutlineIcon),
            color: CarPlayDashboardColor.color(named: card.summary.color) ?? .haPrimary,
            title: context.strings.home.label(for: card.summary),
            subtitle: context.strings.summaryText(status),
            action: card.tapAction
        )
    }

    private mutating func add(_ card: HADashboardShortcutCard) {
        // A link to somewhere the car can't go is no use in it, nor is one that doesn't say where.
        guard selection(for: card.tapAction, entityId: nil) != .none,
              let title = [card.label, card.description].compactMap({ $0 })
              .first(where: { !$0.isEmpty }) else { return }
        append(
            icon: icon(named: card.icon, fallback: .linkIcon),
            color: CarPlayDashboardColor.color(named: card.color) ?? .haPrimary,
            title: title,
            subtitle: card.description == title ? nil : card.description,
            action: card.tapAction
        )
    }

    private mutating func add(_ card: HADashboardButtonCard) {
        if let entityId = card.entity {
            addEntity(
                entityId,
                name: card.name,
                icon: card.icon,
                color: card.color,
                // A button's own default is to toggle what it is about.
                action: card.tapAction ?? .toggle
            )
            return
        }
        guard selection(for: card.tapAction, entityId: nil) != .none,
              let title = context.presenter.text(card.name, defaultParts: [], entityId: "", entity: nil) else { return }
        append(
            icon: icon(named: card.icon, fallback: .gestureTapButtonIcon),
            color: CarPlayDashboardColor.color(named: card.color) ?? .haPrimary,
            title: title,
            subtitle: nil,
            action: card.tapAction
        )
    }

    private mutating func add(_ row: HADashboardRow) {
        let parent = position
        position = "\(parent)/\(row.id)"
        defer { position = parent }
        switch row.content {
        case let .entity(entity):
            addEntity(
                entity.entity,
                name: entity.name,
                icon: entity.icon,
                color: entity.color,
                action: entity.tapAction
            )
        case let .section(label):
            open(title: label)
        case let .buttons(entities):
            entities.forEach { addEntity($0.entity, name: $0.name, icon: $0.icon) }
        case let .conditional(conditional):
            if conditional.conditions.areMet(in: conditions) {
                add(conditional.row)
            }
        case let .button(button):
            addButton(name: button.name, icon: button.icon, entityId: button.entity, action: button.tapAction)
        case let .performAction(action):
            addButton(
                name: action.name,
                icon: action.icon,
                entityId: action.entity,
                action: .performAction(action.call)
            )
        case .divider, .text, .weblink, .attribute, .cast, .unknown:
            break
        }
    }

    private mutating func addButton(name: String?, icon: String?, entityId: String?, action: HADashboardAction?) {
        guard selection(for: action, entityId: entityId) != .none,
              let title = name ?? entityId.map(context.entityName) else { return }
        append(
            entityId: entityId,
            icon: self.icon(named: icon, fallback: .gestureTapButtonIcon),
            color: .haPrimary,
            title: title,
            subtitle: nil,
            action: action
        )
    }

    // MARK: - Items

    private mutating func addEntity(
        _ entityId: String,
        name: HADashboardEntityContent? = nil,
        state: HADashboardEntityContent? = nil,
        icon: String? = nil,
        color: String? = nil,
        action: HADashboardAction? = nil
    ) {
        // An entity the server doesn't have (any more) is nothing to look at while driving.
        guard let entity = context.states.entity(entityId) else { return }
        let presenter = context.presenter
        let domain = DashboardEntityState.domain(of: entityId)
        append(
            entityId: entityId,
            icon: presenter.icon(entityId: entityId, entity: entity, override: icon),
            color: CarPlayDashboardColor.color(presenter.themedColor(entity: entity, override: color)),
            title: presenter.text(name, defaultParts: [], entityId: entityId, entity: entity)
                ?? presenter.name(entityId: entityId, entity: entity),
            subtitle: presenter.text(
                state,
                defaultParts: DashboardEntityPresenter.defaultStateParts(forDomain: domain),
                entityId: entityId,
                entity: entity
            ),
            action: action ?? .moreInfo(entityId: nil)
        )
    }

    private mutating func append(
        entityId: String? = nil,
        icon: MaterialDesignIcons,
        color: UIColor,
        title: String,
        subtitle: String?,
        action: HADashboardAction?
    ) {
        // A card can list the same entity more than once, each with an action of its own.
        let place = "\(position)#\(entityId ?? "")"
        let count = placeCounts[place, default: 0]
        placeCounts[place] = count + 1
        let selection = selection(for: action, entityId: entityId)
        current.items.append(CarPlayDashboardItem(
            id: "\(place)#\(count)",
            entityId: entityId,
            icon: icon,
            // A theme's colours are made anew each time and never equal one another. Rows are redrawn when
            // their items differ, so an item has the plain colour they come down to.
            color: color.resolvedColor(with: .current),
            title: title,
            subtitle: subtitle,
            selection: selection,
            question: selection == .none ? nil : question(for: action, entityId: entityId)
        ))
    }

    /// What the card says to ask before its action runs, except of the users it exempts.
    private func question(for action: HADashboardAction?, entityId: String?) -> String? {
        guard let action, let confirmation = action.confirmation,
              !confirmation.exemptedUserIds.contains(where: { $0 == context.hass.user?.id }) else { return nil }
        return context.confirmationText(for: DashboardConfirmationRequest(
            action: action.unconfirmed,
            entityId: entityId,
            confirmation: confirmation
        ))
    }

    private func icon(named name: String?, fallback: MaterialDesignIcons) -> MaterialDesignIcons {
        guard let name, !name.isEmpty else { return fallback }
        return MaterialDesignIcons(serversideValueNamed: name, fallback: fallback)
    }

    // MARK: - Selecting an item

    /// What selecting an item does in the car, from what tapping its card does on a phone.
    ///
    /// There are no entity details in the car: where a tap would open them, it controls the entity
    /// instead, the way the rest of the app's CarPlay screens do.
    private func selection(for action: HADashboardAction?, entityId: String?) -> CarPlayDashboardItem.Selection {
        guard let action else { return .none }
        switch action.unconfirmed {
        case .none, .url, .assist, .fireDomEvent, .unknown, .confirmed:
            return .none
        case let .moreInfo(other):
            // Another entity's details are not what the item says it is.
            guard other == nil || other == entityId else { return .none }
            return entitySelection(entityId)
        case let .navigate(path, _):
            return page.destination(navigationPath: path, isDashboard: isDashboard).map { .page($0) } ?? .none
        case .toggle:
            return entitySelection(entityId)
        case let .performAction(call):
            return .perform(call)
        }
    }

    private func entitySelection(_ entityId: String?) -> CarPlayDashboardItem.Selection {
        guard let entityId, let domain = Domain(entityId: entityId) else { return .none }
        if domain == .camera {
            return cameraSelection(entityId)
        }
        guard domain.isCarPlaySupported else { return .none }
        return domain.hasControlScreen ? .controls : .mainAction
    }

    private func cameraSelection(_ entityId: String) -> CarPlayDashboardItem.Selection {
        // The cards that open CarPlay's video player came with iOS 26.4.
        guard #available(iOS 26.4, macOS 26.4, *), let entity = context.states.entity(entityId) else { return .none }
        return .camera(CarPlayCamera(
            serverId: serverId,
            entityId: entityId,
            name: context.presenter.name(entityId: entityId, entity: entity),
            isAvailable: entity.state != Domain.State.unavailable.rawValue
        ))
    }
}
#endif
