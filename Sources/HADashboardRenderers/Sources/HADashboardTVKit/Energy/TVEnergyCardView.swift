#if os(tvOS)
import SwiftUI

/// One of the energy cards, over the period of its collection.
struct TVEnergyCardView: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.tvEnergyCollections) private var shared
    /// For a card that is on no page.
    @StateObject private var own = TVEnergyCollections()

    let card: HADashboardEnergyCard

    var body: some View {
        TVEnergyCollectionCardView(
            card: card,
            collection: (shared ?? own).collection(
                for: card.options.collectionKey,
                timeZone: context.presenter.timeZone
            )
        )
    }
}

/// The same, once it is known which collection it follows.
private struct TVEnergyCollectionCardView: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.dashboardTheme) private var theme
    @Environment(\.tvDashboardStrings) private var strings
    @ObservedObject var collection: TVEnergyCollection

    let card: HADashboardEnergyCard

    init(card: HADashboardEnergyCard, collection: TVEnergyCollection) {
        self.card = card
        self.collection = collection
    }

    private var preferences: EnergyDashboardPreferences {
        context.energyPreferences
    }

    var body: some View {
        content
            .task(id: "\(collection.loadKey)|\(preferences.allStatistics)") {
                await collection.follow(context, readsPower: card.kind == .powerSourcesGraph)
            }
    }

    @ViewBuilder private var content: some View {
        if EnergyDashboardStrategy.needsSetup(preferences) {
            // Once for the page, by the card that is on every energy dashboard, or by a card of its own.
            TVMessageCardView(title: card.options.title, message: strings.energy.notSetUp)
        } else {
            switch card.kind {
            case .energyDateSelection:
                TVEnergyPeriodView(collection: collection, options: card.options)
            case .energyCompare:
                if collection.isComparing {
                    TVEnergyCompareView(collection: collection)
                }
            case .powerSankey, .waterFlowSankey, .gasFlowSankey:
                // Of this moment, whatever the period.
                TVEnergyLiveSankeyCard(card: card, states: context.states)
            case .powerSourcesGraph:
                TVEnergyPowerGraphCard(card: card, collection: collection, states: context.states)
            default:
                if let data = collection.data {
                    figures(data)
                } else {
                    TVMessageCardView(
                        title: card.options.title,
                        message: collection.hasFailed ? strings.energy.failed : context.strings.statisticsLoading
                    )
                }
            }
        }
    }

    @ViewBuilder private func figures(_ data: TVEnergyData) -> some View {
        let writer = TVEnergyWriter(context: context, metadata: data.metadata, strings: strings.energy)
        let source = TVEnergyGraphSource(
            card: card,
            collection: collection,
            data: data,
            preferences: preferences,
            writer: writer,
            theme: theme
        )
        switch card.kind {
        case .energyDistribution:
            TVEnergyDistributionView(
                card: card,
                data: data,
                includesNow: collection.range.end >= Date(),
                writer: writer,
                states: context.states
            )
        case .energyUsageGraph:
            TVEnergyGraphCard(content: source.usage)
        case .energySolarGraph:
            TVEnergyGraphCard(content: source.resource(.solar))
        case .energyGasGraph:
            TVEnergyGraphCard(content: source.resource(.gas))
        case .energyWaterGraph:
            TVEnergyGraphCard(content: source.resource(.water))
        case .energyDevicesDetailGraph:
            TVEnergyGraphCard(content: source.devices)
        case .energyDevicesGraph:
            TVEnergyDevicesView(card: card, data: data, writer: writer)
        case .energySourcesTable:
            TVEnergySourcesTableView(
                card: card,
                data: data,
                combines: collection.combinesSources ?? false,
                writer: writer
            )
        case .energySolarConsumedGauge:
            TVEnergyGaugeView(kind: .solarConsumed, data: data, writer: writer)
        case .energySelfSufficiencyGauge:
            TVEnergyGaugeView(kind: .selfSufficiency, data: data, writer: writer)
        case .energyGridNeutralityGauge:
            TVEnergyGaugeView(kind: .gridNeutrality, data: data, writer: writer)
        case .energyCarbonConsumedGauge:
            TVEnergyGaugeView(kind: .carbonConsumed, data: data, writer: writer)
        case .energyGridBalance:
            TVEnergyGridBalanceView(card: card, data: data, writer: writer)
        case .energySankey, .waterSankey, .gasSankey:
            TVEnergySankeyCard(content: TVSankeyContent(card: card, data: data, context: context, writer: writer))
        case .energyDateSelection, .energyCompare, .powerSankey, .waterFlowSankey, .gasFlowSankey,
             .powerSourcesGraph:
            // Drawn above, without the statistics.
            EmptyView()
        case .unknown:
            TVUnsupportedCardView(type: card.kind.rawValue)
        }
    }
}
#endif
