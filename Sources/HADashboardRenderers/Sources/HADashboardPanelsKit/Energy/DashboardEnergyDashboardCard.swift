import HADashboardUIKit
import SwiftUI

/// An energy card a dashboard places, drawn as the energy page draws the same card, over the
/// period of its collection: the frontend's `hui-energy-*-card`s outside the energy dashboard.
/// The `energy-date-selection` card is the collection's period selector, on a card.
struct DashboardEnergyDashboardCard<Host: DashboardPanelsHost>: View {
    @Environment(\.dashboardPanelStrings) private var strings
    @ObservedObject private var host: Host
    @ObservedObject private var collection: DashboardEnergyCollection
    @State private var isPickingRange = false
    @State private var download: DashboardShareItem?

    private let card: HADashboardEnergyCard

    init(card: HADashboardEnergyCard, host: Host, collection: DashboardEnergyCollection) {
        self.card = card
        self.host = host
        self.collection = collection
    }

    private var context: DashboardContext {
        host.context
    }

    private var preferences: EnergyDashboardPreferences {
        host.energyPreferences
    }

    var body: some View {
        content
            .task(id: collection.loadKey(preferences)) {
                await collection.load(host: host)
            }
    }

    @ViewBuilder private var content: some View {
        if card.kind == .energyDateSelection {
            dateSelection
        } else if let energyCard = EnergyCard(configuration: card) {
            if EnergyDashboardStrategy.needsSetup(preferences) {
                HAMessageCard(header: card.options.title ?? card.kind.rawValue, message: strings.energyNotSetUp)
            } else if let data = collection.data {
                DashboardEnergyCardView(
                    card: energyCard,
                    preferences: preferences,
                    data: data,
                    range: collection.range,
                    period: collection.period,
                    combineFlag: collection.combinesSources,
                    isComparing: collection.isComparing,
                    currency: host.currency,
                    titleOverride: card.options.title,
                    groupingOverride: EnergySankeyGrouping(options: card.options, hass: context.hass)
                )
            } else if collection.hasFailed {
                HAMessageCard(header: card.options.title ?? card.kind.rawValue, message: strings.energyFailed)
            } else {
                HACard {
                    ProgressView()
                        .frame(maxWidth: .infinity, minHeight: 120)
                }
            }
        } else {
            HAMessageCard(
                header: context.strings.cardNotAvailable,
                message: context.strings.cardNotAvailableMessage(card.kind.rawValue)
            )
        }
    }

    /// `hui-energy-date-selection-card`: the period selector the energy page floats at its foot,
    /// on a card.
    private var dateSelection: some View {
        let calendar = collection.calendar
        let range = collection.range
        let options = card.options
        return HAEnergyDateSelection(
            title: range.title(presenter: context.presenter, calendar: calendar),
            subtitle: range.subtitle(calendar: calendar),
            labels: HAEnergyDateSelectionLabels(
                selectPeriod: strings.energyDateSelectPeriod,
                now: strings.energyDateNow,
                previous: strings.energyDatePrevious,
                next: strings.energyDateNext,
                moreOptions: strings.energyDateMoreOptions,
                compare: strings.energyDateCompare,
                combineSources: strings.energyDateCombineSources,
                downloadData: strings.energyDateDownloadData
            ),
            isLoading: collection.isLoading,
            isComparing: collection.isComparing,
            allowsCompare: options.disablesCompare != true,
            isCombiningSources: options.showsCombineSources == true && preferences.hasCombinableSources()
                ? collection.combinesSources ?? false : nil,
            onPickPeriod: { isPickingRange = true },
            onNow: { collection.range = range.containingNow(calendar: calendar) },
            onPrevious: { collection.range = range.shifted(forward: false, calendar: calendar) },
            onNext: { collection.range = range.shifted(forward: true, calendar: calendar) },
            onToggleCompare: { collection.isComparing.toggle() },
            onToggleCombineSources: { collection.combinesSources = !(collection.combinesSources ?? false) },
            onDownload: {
                if let url = collection.data?.downloadFile() {
                    download = DashboardShareItem(items: [url])
                }
            },
            background: .card
        )
        .sheet(isPresented: $isPickingRange) {
            DashboardEnergyRangeSheet(range: $collection.range, presenter: context.presenter)
                .presentationDetents([.large])
                .haLeavesPageBackground()
        }
        .dashboardShareSheet(item: $download)
    }
}
