import HADashboardUIKit

/// Something the history and activity pages can be pointed at, as a row of their sources says
/// it: what it is called, what it is in, and its icon.
struct DashboardTargetChoice: Identifiable, Hashable {
    let item: HistoryTarget.Item
    let name: String
    let context: String?
    let icon: MaterialDesignIcons

    var id: HistoryTarget.Item {
        item
    }

    /// Describes something picked, by the registries and states of a home.
    @MainActor
    init(item: HistoryTarget.Item, context: DashboardContext) {
        self.item = item
        let hass = context.hass
        func areaName(_ areaId: String?) -> String? {
            areaId.flatMap { id in hass.areas.first { $0.areaId == id }?.name }
        }
        switch item {
        case let .entity(entityId):
            let entity = context.states.entity(entityId)
            let registry = hass.entities[entityId]
            let device = registry?.deviceId.flatMap { hass.devices[$0] }
            self.name = context.presenter.name(entityId: entityId, entity: entity)
            self.context = [areaName(registry?.areaId ?? device?.areaId), device?.displayName]
                .compactMap { $0 }.joined(separator: " ▸ ").nilIfEmpty
            self.icon = context.presenter.icon(entityId: entityId, entity: entity)
        case let .device(deviceId):
            let device = hass.devices[deviceId]
            self.name = device?.displayName ?? deviceId
            self.context = areaName(device?.areaId)
            self.icon = .devicesIcon
        case let .area(areaId):
            let area = hass.areas.first { $0.areaId == areaId }
            self.name = area?.name ?? areaId
            self.context = area?.floorId.flatMap { id in hass.floors.first { $0.floorId == id }?.name }
            self.icon = area?.icon
                .map { MaterialDesignIcons(serversideValueNamed: $0, fallback: .textureBoxIcon) } ?? .textureBoxIcon
        case let .floor(floorId):
            let floor = hass.floors.first { $0.floorId == floorId }
            self.name = floor?.name ?? floorId
            self.context = nil
            self.icon = MaterialDesignIcons(
                serversideValueNamed: floor?.displayIcon ?? "mdi:home-floor-0",
                fallback: .homeFloor0Icon
            )
        case let .label(labelId):
            self.name = labelId
            self.context = nil
            self.icon = .labelOutlineIcon
        }
    }

    /// Everything of a home that can be picked, by kind, in name order.
    @MainActor
    static func all(in context: DashboardContext) -> [(kind: Kind, choices: [DashboardTargetChoice])] {
        let hass = context.hass
        func sorted(_ choices: [DashboardTargetChoice]) -> [DashboardTargetChoice] {
            choices.sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
        }
        return [
            (
                .entities,
                sorted(context.states.all.map { DashboardTargetChoice(item: .entity($0.entityId), context: context) })
            ),
            (.devices, sorted(hass.devices.keys.map { DashboardTargetChoice(item: .device($0), context: context) })),
            (.areas, sorted(
                hass.floors.map { DashboardTargetChoice(item: .floor($0.floorId), context: context) }
                    + hass.areas.map { DashboardTargetChoice(item: .area($0.areaId), context: context) }
            )),
        ]
    }

    /// The kinds the frontend's target picker groups what is picked by, in its order.
    enum Kind: CaseIterable {
        case entities
        case devices
        case areas
        case labels

        func title(_ strings: DashboardPanelStrings) -> String {
            switch self {
            case .entities: strings.historyTargetEntities
            case .devices: strings.historyTargetDevices
            case .areas: strings.historyTargetAreas
            case .labels: strings.historyTargetLabels
            }
        }

        static func of(_ item: HistoryTarget.Item) -> Kind {
            switch item {
            case .entity: .entities
            case .device: .devices
            case .area, .floor: .areas
            case .label: .labels
            }
        }
    }
}

private extension String {
    var nilIfEmpty: String? {
        isEmpty ? nil : self
    }
}
