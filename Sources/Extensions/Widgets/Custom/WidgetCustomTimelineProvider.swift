import AppIntents
import GRDB
import Shared
import SwiftUI
import WidgetKit

struct WidgetCustomEntry: TimelineEntry {
    var date: Date
    var widget: CustomWidget?
    var magicItemInfoProvider: MagicItemProviderProtocol
    var entitiesState: [MagicItem: WidgetEntityState]
    var showLastUpdateTime: Bool
    var showStates: Bool
    /// The tile whose action just finished, confirmed with a ring around its icon.
    var completion: CustomWidgetItemCompletion.Completion?
}

@available(iOS 17, *)
struct WidgetCustomTimelineProvider: WidgetSingleEntryTimelineProvider {
    typealias Entry = WidgetCustomEntry
    typealias Intent = WidgetCustomAppIntent

    var expiration: Measurement<UnitDuration> {
        WidgetCustomConstants.expiration
    }

    func makePreviewEntry(in context: some WidgetTimelineContext) -> WidgetCustomEntry {
        let items = WidgetPreviewSample.entities
            .prefix(WidgetFamilySizes.sizeForPreview(for: context.family))
            .map(\.magicItem)
        return .init(
            date: .now,
            widget: .init(
                id: WidgetPreviewSample.serverId,
                name: L10n.Widgets.Preview.Custom.title,
                items: items
            ),
            magicItemInfoProvider: WidgetPreviewMagicItemProvider(),
            entitiesState: WidgetPreviewSample.entitiesState(for: items),
            showLastUpdateTime: false,
            showStates: true
        )
    }

    func timeline(
        for configuration: WidgetCustomAppIntent,
        in context: some WidgetTimelineContext
    ) async -> Timeline<WidgetCustomEntry> {
        if context.isPreview {
            return .init(entries: [makePreviewEntry(in: context)], policy: .never)
        }
        let entry = await makeTimelineEntry(for: configuration, in: context)
        let policy = TimelineReloadPolicy.after(
            Current.date().addingTimeInterval(expiration.converted(to: .seconds).value)
        )
        guard entry.completion != nil else {
            return .init(entries: [entry], policy: policy)
        }
        // The ring confirming the tile's action sweeps from this redraw on, and comes off by itself
        // without another reload.
        var settled = entry
        settled.date = entry.date.addingTimeInterval(CustomWidgetItemCompletion.ringDuration)
        settled.completion = nil
        return .init(entries: [entry, settled], policy: policy)
    }

    func makeSnapshotEntry(
        for configuration: WidgetCustomAppIntent,
        in context: some WidgetTimelineContext
    ) async -> WidgetCustomEntry {
        let widget = widget(configuration: configuration, context: context)
        return await .init(
            date: .now,
            widget: widget,
            magicItemInfoProvider: WidgetMagicItemInfoProvider.load(),
            entitiesState: [:],
            showLastUpdateTime: configuration.showLastUpdateTime,
            showStates: configuration.showStates
        )
    }

    func makeTimelineEntry(
        for configuration: WidgetCustomAppIntent,
        in context: some WidgetTimelineContext
    ) async -> WidgetCustomEntry {
        let widget = widget(configuration: configuration, context: context)
        // Before anything is loaded, so a slow refresh doesn't spend the window it has to confirm in.
        let completion = widget.flatMap { CustomWidgetItemCompletion.recent(widgetId: $0.id, at: Current.date()) }
        let entitiesState = await entitiesState(configuration: configuration, widget: widget)
        let magicItemInfoProvider = await WidgetMagicItemInfoProvider.load()

        // Dated once everything is loaded: the ring sweeps from this entry's date.
        return .init(
            date: .now,
            widget: widget,
            magicItemInfoProvider: magicItemInfoProvider,
            entitiesState: entitiesState,
            showLastUpdateTime: configuration.showLastUpdateTime,
            showStates: configuration.showStates,
            completion: completion
        )
    }

    private func widget(configuration: WidgetCustomAppIntent, context: some WidgetTimelineContext) -> CustomWidget? {
        var widgetId = configuration.widget?.id
        if widgetId == nil {
            do {
                widgetId = try CustomWidget.widgets()?.first?.id
            } catch {
                Current.Log.error("Failed to get list of custom widgets, error: \(error.localizedDescription)")
            }
        }

        do {
            let widget = try CustomWidget.widgets()?.first { $0.id == widgetId }

            // This prevents widgets displaying more items than the widget family size supports
            let newWidgetWithPrefixedItems = CustomWidget(
                id: widget?.id ?? "Uknown",
                name: widget?.name ?? "Uknown",
                items: Array((widget?.items ?? []).prefix(WidgetFamilySizes.size(for: context.family))),
                itemsStates: widget?.itemsStates ?? [:]
            )

            return newWidgetWithPrefixedItems
        } catch {
            Current.Log
                .error(
                    "Failed to load widgets in WidgetCustomTimelineProvider, id: \(String(describing: widgetId)), error: \(error.localizedDescription)"
                )
            return nil
        }
    }

    private func entitiesState(
        configuration: WidgetCustomAppIntent,
        widget: CustomWidget?
    ) async -> [MagicItem: WidgetEntityState] {
        guard let widget else { return [:] }

        guard widget.itemsStates.isEmpty else {
            Current.Log
                .verbose(
                    "Avoid fetching states for widget with cached states (e.g. pending confirmation) to prevent delay on widget refresh"
                )
            return [:]
        }

        let stateProvider = WidgetEntityStateProvider(
            logPrefix: "Widget custom",
            cacheValiditySeconds: 1,
            cacheURL: { AppConstants.widgetCachedStates(widgetId: widget.id) },
            shouldFetchStates: { true },
            skipFetchLogMessage: nil,
            itemFilter: { item in
                // No state needed for those domains
                ![.script, .scene, .inputButton].contains(item.domain)
            },
            stateValueFormatter: { state, serverId, entityId in
                "\(StatePrecision.adjustPrecision(serverId: serverId, entityId: entityId, stateValue: state.value)) \(state.unitOfMeasurement ?? "")"
            }
        )

        return await stateProvider.states(showStates: configuration.showStates, items: widget.items)
    }
}

enum WidgetCustomConstants {
    static var expiration: Measurement<UnitDuration> {
        .init(value: 15, unit: .minutes)
    }
}

@available(iOS 17.0, macOS 14.0, watchOS 10.0, *)
struct WidgetCustomAppIntent: AppIntent, WidgetConfigurationIntent {
    static let title: LocalizedStringResource = .init("widgets.custom.title", defaultValue: "Custom widgets")

    static var isDiscoverable: Bool = false

    @Parameter(
        title: "Widget"
    )
    var widget: CustomWidgetEntity?

    @Parameter(
        title: .init("widgets.custom.show_last_update_time.param.title", defaultValue: "Show last update time"),
        default: false
    )
    var showLastUpdateTime: Bool

    @Parameter(
        title: .init("widgets.custom.show_states.param.title_no_beta", defaultValue: "Show states"),
        description: .init(
            "widgets.custom.show_states.description",
            defaultValue: "Displaying latest states is not 100% guaranteed, you can give it a try and check the companion App documentation for more information."
        ),
        default: true
    )
    var showStates: Bool

    static var parameterSummary: some ParameterSummary {
        Summary()
    }

    func perform() async throws -> some IntentResult {
        .result()
    }
}

@available(macOS 13.0, *)
struct CustomWidgetEntity: AppEntity {
    static let typeDisplayRepresentation = TypeDisplayRepresentation(name: "Custom Widget")

    static let defaultQuery = CustomWidgetAppEntityQuery()

    var id: String
    var name: String
    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(title: "\(name)")
    }

    init(
        id: String,
        name: String
    ) {
        self.id = id
        self.name = name
    }
}

@available(macOS 13.0, *)
struct CustomWidgetAppEntityQuery: EntityQuery, EntityStringQuery {
    func entities(for identifiers: [String]) async throws -> [CustomWidgetEntity] {
        widgets().filter { identifiers.contains($0.id) }.map { .init(id: $0.id, name: $0.name) }
    }

    func entities(matching string: String) async throws -> IntentItemCollection<CustomWidgetEntity> {
        .init(items: widgets().filter { $0.name.lowercased().contains(string.lowercased()) }.map { .init(
            id: $0.id,
            name: $0.name
        ) })
    }

    func suggestedEntities() async throws -> IntentItemCollection<CustomWidgetEntity> {
        .init(items: widgets().map { .init(id: $0.id, name: $0.name) })
    }

    private func widgets() -> [CustomWidget] {
        do {
            return try Current.database().read { db in
                try CustomWidget.fetchAll(db)
            }
        } catch {
            Current.Log
                .error("Failed to load widgets in CustomWidgetAppEntityQuery, error: \(error.localizedDescription)")
            return []
        }
    }
}
