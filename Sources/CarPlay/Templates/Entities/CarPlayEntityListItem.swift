#if canImport(CarPlay)
import CarPlay
import Foundation
import HAKit
import Shared

final class CarPlayEntityListItem: CarPlayListItemProvider {
    static let executingSubtitle = L10n.CarPlay.QuickAccess.Execute.inProgress
    private static let minimumExecutingDuration: TimeInterval = 1.5

    struct DisplayContent {
        let title: String
        let subtitle: String?
        let icon: MaterialDesignIcons
        /// Resolved, so that it can be compared: the entities' own colors are dynamic.
        let iconColor: UIColor
    }

    var serverId: String
    var entity: HAEntity
    let magicItem: MagicItem?
    let magicItemInfo: MagicItem.Info?
    /// Made when it is first asked for: tiles are drawn from the content instead.
    private lazy var line: CarPlayListLine = {
        let line = CarPlayListLine()
        line.show(lineContent())
        isLineMade = true
        return line
    }()

    private var isLineMade = false
    var template: CPListItem { line.item }
    weak var interfaceController: CPInterfaceController?
    var area: String?
    var onDeferredPresentationUpdate: (() -> Void)?
    private var temporaryDetailText: String?
    private var executingStartedAt: Date?
    private var pendingExecutingClearWorkItem: DispatchWorkItem?

    private static let detailTextSeparator = " • "

    /// Whether the entity has a dynamic icon that changes based on state
    private var entityHasDynamicIcon: Bool {
        Domain(entityId: entity.entityId)?.hasStateDependentIcon ?? false
    }

    /// Whether the entity has a state that doesnt bring value to the user when accessing from the car
    private var entityHasIrrelevantState: Bool {
        Domain(entityId: entity.entityId)?.hasIrrelevantState ?? false
    }

    /// Whether tapping this entity opens a control screen (climate) rather than executing — such
    /// rows carry a chevron, like folders, to signal the navigation.
    private var entityHasControlScreen: Bool {
        Domain(entityId: entity.entityId)?.hasControlScreen ?? false
    }

    init(
        serverId: String,
        entity: HAEntity,
        magicItem: MagicItem? = nil,
        magicItemInfo: MagicItem.Info? = nil,
        area: String? = nil
    ) {
        self.entity = entity
        self.serverId = serverId
        self.magicItem = magicItem
        self.magicItemInfo = magicItemInfo
        self.area = area
    }

    func update(serverId: String, entity: HAEntity) {
        self.entity = entity
        self.serverId = serverId

        // Keep the temporary executing subtitle visible long enough even if the server
        // state updates immediately after the action is triggered.
        if temporaryDetailText == Self.executingSubtitle {
            scheduleExecutingClearIfNeeded()
        }

        refreshTemplate()
    }

    /// Whether an action started from this row is still in flight, so a repeat tap doesn't run it
    /// a second time. Deliberately not the "Executing…" subtitle, which lingers a moment past the
    /// call so it doesn't flash by — a tap in that window is a legitimate second action.
    private(set) var isOperationInFlight = false

    func setExecutingState(_ isExecuting: Bool) {
        isOperationInFlight = isExecuting
        if isExecuting {
            pendingExecutingClearWorkItem?.cancel()
            pendingExecutingClearWorkItem = nil
            executingStartedAt = Date()
            temporaryDetailText = Self.executingSubtitle
            refreshTemplate()
        } else {
            scheduleExecutingClearIfNeeded()
        }
    }

    private func scheduleExecutingClearIfNeeded() {
        guard temporaryDetailText == Self.executingSubtitle else { return }
        guard let executingStartedAt else {
            temporaryDetailText = nil
            refreshTemplate()
            return
        }

        pendingExecutingClearWorkItem?.cancel()
        let delay = max(0, Self.minimumExecutingDuration - Date().timeIntervalSince(executingStartedAt))
        let workItem = DispatchWorkItem { [weak self] in
            guard let self else { return }
            pendingExecutingClearWorkItem = nil
            self.executingStartedAt = nil
            temporaryDetailText = nil
            refreshTemplate()
            onDeferredPresentationUpdate?()
        }
        pendingExecutingClearWorkItem = workItem

        if delay == 0 {
            workItem.perform()
        } else {
            DispatchQueue.main.asyncAfter(deadline: .now() + delay, execute: workItem)
        }
    }

    private func refreshTemplate() {
        guard isLineMade else { return }
        line.show(lineContent())
    }

    private func lineContent() -> CarPlayListLine.Content {
        let content = currentDisplayContent()
        return CarPlayListLine.Content(
            title: content.title,
            subtitle: content.subtitle,
            icon: content.icon,
            iconColor: content.iconColor,
            accessoryType: entityHasControlScreen ? .disclosureIndicator : .none
        )
    }

    func tile() -> CarPlayTile {
        let content = currentDisplayContent()
        return CarPlayTile(
            icon: content.icon,
            iconColor: content.iconColor,
            title: content.title,
            subtitle: content.subtitle,
            accessorySymbolName: entityHasControlScreen ? "chevron.forward" : nil
        )
    }

    func currentDisplayContent() -> DisplayContent {
        var displayText = entity.attributes.friendlyName ?? entity.entityId
        let componentIcons = Current.entityComponentIcons().iconsMap(for: serverId)

        let customIconColor = (magicItem?.customization?.customIconColor).map { UIColor(hex: $0) }
        let iconColor = entity.stateIconColor(customColor: customIconColor)

        var icon = entity.getMDI(componentIcons: componentIcons)
        if let magicItem, let magicItemInfo {
            displayText = magicItem.name(info: magicItemInfo)

            let userHasCustomizedIcon = magicItem.customization?.iconIsCustomized == true
            if !entityHasDynamicIcon || userHasCustomizedIcon {
                // Use the configured icon, respecting any explicit user customization.
                icon = magicItem.icon(info: magicItemInfo)
            }
        }

        var detailText: String?
        if entityHasIrrelevantState {
            // No state worth showing, but where the item lives still is: keep the area on its own
            // rather than dropping the line entirely.
            detailText = area
        } else {
            var renderedDetailText = getContextualStateDescription()
            if let area, !renderedDetailText.isEmpty {
                renderedDetailText += Self.detailTextSeparator + area
            }
            detailText = renderedDetailText
        }

        if let temporaryDetailText {
            detailText = temporaryDetailText
        }

        return DisplayContent(
            title: displayText,
            subtitle: detailText,
            icon: icon,
            iconColor: (iconColor ?? .haPrimary).resolvedColor(with: .current)
        )
    }

    /// Returns a context-aware state description based on entity domain and device class
    private func getContextualStateDescription() -> String {
        if let domain = Domain(entityId: entity.entityId) {
            return domain.contextualStateDescription(for: entity, serverId: serverId)
        }

        let baseState = entity.localizedState.leadingCapitalized

        // Add unit of measurement if available
        if let unitOfMeasurement = entity.attributes.dictionary["unit_of_measurement"] {
            return "\(baseState) \(unitOfMeasurement)"
        }

        return baseState
    }
}
#endif
