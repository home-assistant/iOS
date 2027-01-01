#if os(tvOS)
/// What a flow diagram's card shows: the diagram, and how its names and figures are written.
@MainActor
struct TVSankeyContent {
    let title: String?
    let sankey: EnergySankey
    let emptyText: String
    let name: (EnergySankey.Node) -> String
    let value: (Double) -> String
}

extension TVSankeyContent {
    /// `energy-sankey`, `water-sankey` and `gas-sankey`: of the period.
    init(card: HADashboardEnergyCard, data: TVEnergyData, context: DashboardContext, writer: TVEnergyWriter) {
        let preferences = context.energyPreferences
        let grouping = EnergySankeyGrouping(options: card.options, hass: context.hass)
        let unit: String
        let sankey: EnergySankey
        switch card.kind {
        case .waterSankey:
            unit = data.unit(
                of: preferences.waterSources.map(\.statistic) + preferences.waterDevices.map(\.statistic),
                fallback: "L"
            )
            sankey = .resource(.water, preferences: preferences, changes: data.changes, grouping: grouping)
        case .gasSankey:
            unit = data.unit(
                of: preferences.gasSources.map(\.statistic) + preferences.gasDevices.map(\.statistic),
                fallback: "m³"
            )
            sankey = .resource(.gas, preferences: preferences, changes: data.changes, grouping: grouping)
        default:
            unit = "kWh"
            sankey = .energy(preferences: preferences, changes: data.changes, grouping: grouping)
        }
        self.init(card: card, sankey: sankey, writer: writer) { writer.amount($0, unit: unit) }
    }

    /// `power-sankey`, `water-flow-sankey` and `gas-flow-sankey`: of this moment.
    init(card: HADashboardEnergyCard, states: DashboardStateStore, context: DashboardContext, writer: TVEnergyWriter) {
        let preferences = context.energyPreferences
        let grouping = EnergySankeyGrouping(options: card.options, hass: context.hass)
        if card.kind == .powerSankey {
            let sankey = EnergySankey.power(
                preferences: preferences,
                reading: { EnergyLiveReading.watts(states.entity($0)) },
                grouping: grouping
            )
            self.init(card: card, sankey: sankey, writer: writer, value: writer.power)
        } else {
            let sankey = EnergySankey.flow(
                card.kind == .gasFlowSankey ? .gas : .water,
                preferences: preferences,
                reading: { EnergyLiveReading.flow(states.entity($0)) },
                grouping: grouping
            )
            self.init(card: card, sankey: sankey, writer: writer) {
                "\(writer.number($0, fractionDigits: 0 ... 1)) L/min"
            }
        }
    }

    private init(
        card: HADashboardEnergyCard,
        sankey: EnergySankey,
        writer: TVEnergyWriter,
        value: @escaping (Double) -> String
    ) {
        // What is left over is called that in full only beside the small devices, which are "other" too.
        let hasOthers = sankey.columns.joined().contains { $0.label == nil }
        self.init(
            title: card.options.title,
            sankey: sankey,
            emptyText: card.kind.isOfNow ? writer.strings.nothingNow : writer.strings.noData,
            name: { node in
                guard let label = node.label, hasOthers || label != .phrase(.untrackedConsumption) else {
                    return writer.strings.other
                }
                return writer.text(label)
            },
            value: value
        )
    }
}
#endif
