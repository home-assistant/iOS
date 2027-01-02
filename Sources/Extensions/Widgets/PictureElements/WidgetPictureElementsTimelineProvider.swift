import AppIntents
import Foundation
import Shared
import UIKit
import WidgetKit

@available(iOS 17, *)
struct WidgetPictureElementsTimelineProvider: WidgetSingleEntryTimelineProvider {
    typealias Entry = WidgetPictureElementsEntry
    typealias Intent = WidgetPictureElementsAppIntent

    var store = WidgetPictureElementsStore()

    var expiration: Measurement<UnitDuration> {
        .init(value: 15, unit: .minutes)
    }

    func makePreviewEntry(in context: some WidgetTimelineContext) -> WidgetPictureElementsEntry {
        WidgetPictureElementsSample.entry(size: Self.size(of: context))
    }

    func makeSnapshotEntry(
        for configuration: WidgetPictureElementsAppIntent,
        in context: some WidgetTimelineContext
    ) async -> WidgetPictureElementsEntry {
        await makeTimelineEntry(for: configuration, in: context)
    }

    func makeTimelineEntry(
        for configuration: WidgetPictureElementsAppIntent,
        in context: some WidgetTimelineContext
    ) async -> WidgetPictureElementsEntry {
        guard let card = configuration.card.flatMap({ WidgetPictureElementsCardReference(id: $0.id) }) else {
            return .init()
        }
        guard let server = Current.servers.all.first(where: { $0.identifier.rawValue == card.serverId }) else {
            return .init(card: card)
        }
        let layout: WidgetPictureElementsLayout
        switch await store.layout(server: server, card: card) {
        case let .found(found):
            layout = found
        case .gone:
            return .init(card: card, isCardGone: true)
        case .unavailable:
            return .init(card: card)
        }
        let states = await states(of: layout, card: card)
        var entry = await Self.entry(
            card: card,
            layout: named(layout, card: card),
            states: states,
            size: Self.size(of: context),
            scale: Self.scale,
            rotation: configuration.rotation
        ) { path in
            await store.picture(server: server, path: path)
        }
        entry.statesDate = store.statesDate(card: card)
        entry.background = configuration.background
        entry.showNumberedButtons = configuration.showNumberedButtons
        // A picture without entities has nothing that can be read again.
        entry.showLastUpdateTime = configuration.showLastUpdateTime && !layout.entityIds.isEmpty
        return entry
    }

    /// Everything after the server has answered, so that it can be drawn from any source of pictures.
    static func entry(
        card: WidgetPictureElementsCardReference?,
        layout: WidgetPictureElementsLayout,
        states: [String: WidgetEntityState],
        size: CGSize,
        scale: CGFloat,
        rotation: WidgetPictureElementsRotation = .none,
        picture: @escaping @Sendable (String) async -> Data?
    ) async -> WidgetPictureElementsEntry {
        let layerPaths = layout.layers.map { layer in
            layer.imagePath(state: layer.entityId.flatMap { states[$0]?.rawState })
        }
        let pictures = await Self.pictures(at: [layout.imagePath] + layerPaths.compactMap { $0 }, picture)
        // The picture is decoded at the size it is shown at, which its shape gives: an extension
        // has little memory, and the widget is often much larger than its picture one way.
        guard let data = pictures[layout.imagePath],
              let pixelSize = WidgetPictureElementsRenderer.pixelSize(of: data) else {
            return .init(card: card)
        }
        let aspectRatio = pixelSize.width / pixelSize.height
        let geometry = WidgetPictureElementsGeometry(
            size: size,
            aspectRatio: rotation == .none ? aspectRatio : 1 / aspectRatio
        )
        let drawnSize = rotation == .none
            ? geometry.pictureSize
            : CGSize(width: geometry.pictureSize.height, height: geometry.pictureSize.width)
        let layers = zip(layout.layers, layerPaths).compactMap { layer, path in
            path.flatMap { pictures[$0] }.map { (layer: layer, data: $0) }
        }
        guard let rendered = WidgetPictureElementsRenderer.image(
            background: data,
            layers: layers,
            size: drawnSize,
            rotation: rotation,
            scale: WidgetPictureElementsRenderer.scale(for: drawnSize, displayScale: scale)
        ) else {
            return .init(card: card)
        }
        return .init(
            card: card,
            picture: rendered,
            edgeColors: WidgetPictureElementsRenderer.edgeColors(of: rendered),
            geometry: geometry,
            controls: layout.controls.map { control in
                var control = control
                control.position = rotation.turned(control.position)
                return control
            },
            states: states
        )
    }

    /// Asked for together: a server that does not answer is then waited for once, not once for
    /// every picture, and a widget is given little time to draw.
    private static func pictures(
        at paths: [String],
        _ picture: @escaping @Sendable (String) async -> Data?
    ) async -> [String: Data] {
        await withTaskGroup(of: (String, Data?).self) { group in
            for path in Set(paths) {
                group.addTask { await (path, picture(path)) }
            }
            var pictures: [String: Data] = [:]
            for await (path, data) in group {
                pictures[path] = data
            }
            return pictures
        }
    }

    /// The card rarely names its icons, so VoiceOver reads the names the app has stored for the entities.
    private func named(
        _ layout: WidgetPictureElementsLayout,
        card: WidgetPictureElementsCardReference
    ) async -> WidgetPictureElementsLayout {
        let names = await WidgetMagicItemInfoProvider.load()
        var layout = layout
        layout.controls = layout.controls.map { control in
            var control = control
            control.name = control.name
                ?? names.getInfo(for: MagicItem(id: control.entityId, serverId: card.serverId, type: .entity))?.name
            return control
        }
        return layout
    }

    private func states(
        of layout: WidgetPictureElementsLayout,
        card: WidgetPictureElementsCardReference
    ) async -> [String: WidgetEntityState] {
        let states = await WidgetEntityStateProvider(
            logPrefix: "Picture elements",
            cacheValiditySeconds: 1,
            cacheURL: {
                AppConstants.widgetCachedStates(widgetId: "picture-elements-\(card.fileName)")
            },
            shouldFetchStates: { true },
            skipFetchLogMessage: nil,
            itemFilter: { _ in true },
            stateValueFormatter: { state, _, _ in
                state.unitOfMeasurement.map { "\(state.value) \($0)" } ?? state.value
            },
            // One answer is enough to know the server was there. Asking for all of them would stop
            // the time for good on a card that still has an entity which was deleted.
            didFetch: { [store] fetched in
                if !fetched.isEmpty {
                    store.statesWereRead(card: card)
                }
            }
        ).states(
            showStates: true,
            items: layout.entityIds.map { MagicItem(id: $0, serverId: card.serverId, type: .entity) }
        )
        return Dictionary(states.map { ($0.key.id, $0.value) }, uniquingKeysWith: { first, _ in first })
    }

    private static func size(of context: some WidgetTimelineContext) -> CGSize {
        if let context = context as? TimelineProviderContext {
            return context.displaySize
        }
        // Only tests get here: the size of a medium widget on most iPhones.
        return CGSize(width: 364, height: 170)
    }

    private static var scale: CGFloat {
        min(max(UITraitCollection.current.displayScale, 2), 3)
    }
}
