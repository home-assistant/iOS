import HAKit

/// The buttons of an `area-controls` feature: the frontend's `hui-area-controls-card-feature`,
/// with `data/area/area_controls.ts`.
///
/// A button of a kind shows when the area has an entity of that kind; a button of an entity
/// shows when the entity exists and the card does not leave it out.
public enum AreaControls {
    /// How many buttons the feature shows when it does not name its own: the frontend's
    /// `MAX_DEFAULT_AREA_CONTROLS`.
    public static let maxDefaultControls = 4

    /// The entities in an area, by their own area or their device's (`getAreaEntityIds`), apart
    /// from those the card leaves out. Sorted, so that the same area gives the same list.
    public static func entityIds(
        inArea areaId: String,
        hass: HomeAssistantSnapshot,
        excluding excluded: [String]?
    ) -> [String] {
        hass.entities.values.filter { entry in
            let deviceArea = entry.deviceId.flatMap { hass.devices[$0] }.flatMap(hass.areaId(of:))
            return (entry.areaId ?? deviceArea) == areaId && excluded?.contains(entry.entityId) != true
        }
        .map(\.entityId)
        .sorted()
    }

    /// The entities among `entityIds` a button of `control` works: of its domain and device
    /// class, neither hidden nor a configuration or diagnostic entity (`getAreaControlEntities`).
    /// Only an entity with a state can match, as the device class is read from it.
    public static func entityIds(
        _ entityIds: [String],
        for control: AreaControlDomain,
        hass: HomeAssistantSnapshot,
        state: (String) -> HAEntity?
    ) -> [String] {
        entityIds.filter { entityId in
            guard let entity = state(entityId), entity.domain == control.domain.rawValue else {
                return false
            }
            if let deviceClass = control.deviceClass,
               DashboardEntityAttributes(entity).string("device_class") != deviceClass.rawValue {
                return false
            }
            let entry = hass.entities[entityId]
            return entry?.isHidden != true && entry?.entityCategory == nil
        }
    }

    /// The feature's buttons, in the order its controls name them, or one for each kind the area
    /// has, up to ``maxDefaultControls``.
    ///
    /// - Parameters:
    ///   - controls: what the feature's `controls` option names; `nil` for every kind.
    ///   - excluded: the entities the card leaves out.
    ///   - state: the entity's live state.
    public static func buttons(
        controls: [HADashboardAreaControl]?,
        areaId: String,
        excluding excluded: [String]?,
        hass: HomeAssistantSnapshot,
        state: (String) -> HAEntity?
    ) -> [AreaControlButton] {
        let areaEntities = entityIds(inArea: areaId, hass: hass, excluding: excluded)
        let wanted = controls ?? AreaControlDomain.allCases.map { .domain($0.rawValue) }
        let buttons = wanted.compactMap { control -> AreaControlButton? in
            switch control {
            case let .domain(name):
                // A name that is not a kind of entity is an entity's id.
                guard let kind = AreaControlDomain(rawValue: name) else {
                    return button(entityId: name, excluded: excluded, state: state)
                }
                let entities = entityIds(areaEntities, for: kind, hass: hass, state: state).compactMap(state)
                guard let first = entities.first else {
                    return nil
                }
                let groupState = GroupEntities.state(of: entities)
                return AreaControlButton(
                    control: kind,
                    entityIds: entities.map(\.entityId),
                    state: groupState,
                    isActive: EntityStateActivity.isActive(entityId: first.entityId, state: groupState)
                )
            case let .entity(entityId):
                return button(entityId: entityId, excluded: excluded, state: state)
            }
        }
        return controls == nil ? Array(buttons.prefix(maxDefaultControls)) : buttons
    }

    private static func button(
        entityId: String,
        excluded: [String]?,
        state: (String) -> HAEntity?
    ) -> AreaControlButton? {
        guard let entity = state(entityId), excluded?.contains(entityId) != true else {
            return nil
        }
        return AreaControlButton(
            control: nil,
            entityIds: [entityId],
            state: entity.state,
            isActive: EntityStateActivity.isActive(entityId: entityId, state: entity.state)
        )
    }
}
