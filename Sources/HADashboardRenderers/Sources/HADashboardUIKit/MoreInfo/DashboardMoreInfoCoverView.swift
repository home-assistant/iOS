import HAKit
import SwiftUI

/// The details of a cover: a drawing of it that is dragged to where it should go, its open, stop
/// and close buttons and its favourite positions. The app's side of the frontend's
/// `more-info-cover`.
struct DashboardMoreInfoCoverView: View {
    @EnvironmentObject private var context: DashboardContext
    @StateObject private var requests = CoverRequestTracker()
    /// What the drawing controls, once the user has chosen. Until then it is the cover's default.
    @State private var chosenMode: CoverControlMode?
    @State private var drag: HACoverDrag?

    let entity: HAEntity
    /// The cover's registry entry, which has the favourites it saves. Without it the ones every cover
    /// starts with are shown.
    var settings: HADashboardValue?
    let now: Date

    private var cover: CoverRules {
        CoverRules(state: entity.state, attributes: entity.attributes.dictionary)
    }

    private var mode: CoverControlMode {
        chosenMode ?? cover.defaultMode
    }

    var body: some View {
        let cover = cover
        let mode = mode
        let value = cover.currentValue(mode)
        let canSetValue = cover.canSetValue(mode)
        // A tilt that cannot be set is never "unknown": its slats are drawn half open.
        let isValueUnknown = !(mode == .tilt && !canSetValue) && value == nil
        let request = requests.request?.mode == mode ? requests.request : nil
        let dragText = dragText(mode: mode)
        HAMoreInfoCover(
            state: dragText ?? stateText(cover: cover, mode: mode),
            lastChanged: entity.lastChanged,
            now: now,
            changedText: dragHint(cover: cover, mode: mode) ?? requestHint(cover: cover),
            isStateAccented: dragText != nil,
            mode: cover.hasPositionControls && cover.hasTiltControls
                ? Binding(get: { HACoverControlMode(mode) }, set: { chosenMode = $0.runtimeMode })
                : nil,
            positionLabel: context.strings.coverPosition,
            tiltLabel: context.strings.coverTiltPosition,
            buttons: buttons(cover: cover, mode: mode),
            favorites: canSetValue && context.hass.entities[entity.entityId] != nil
                ? favorites(cover: cover, mode: mode)
                : [],
            isUnavailable: cover.isUnavailable
        ) {
            HAStateControlCover(
                shape: DeviceClass.coverShape(cover.deviceClass, mode: mode),
                value: value,
                position: cover.currentValue(.position) ?? 0,
                tiltOpenness: tiltOpenness(cover: cover, mode: mode),
                drawsPosition: !isValueUnknown,
                requestedValue: request?.value,
                canSetValue: canSetValue,
                swipeActions: canSetValue ? [] : swipeActions(cover: cover, mode: mode),
                movement: mode == .position && !isValueUnknown && cover.isMoving
                    ? (cover.isOpening ? .open : .close)
                    : nil,
                isDisabled: cover.isUnavailable,
                label: mode == .tilt ? context.strings.coverTiltPosition : context.strings.coverPosition,
                valueText: { format($0, mode: mode) },
                onSetValue: { set($0, mode: mode) },
                onSwipe: { perform($0 == .open ? .open : .close, mode: mode) },
                onDragChanged: { drag = $0 }
            )
        }
        .onChange(of: entity.lastUpdated) { _ in
            requests.stateDidChange(self.cover)
        }
        .onChange(of: entity.entityId) { _ in
            chosenMode = nil
            drag = nil
            requests.clear()
        }
    }

    // MARK: - What the header says

    /// A value of what is controlled, in words: "70%".
    private func format(_ value: Double, mode: CoverControlMode) -> String {
        context.presenter.attributeText(CoverRules.attribute(for: mode), of: entity, value: value.rounded())
    }

    /// The cover's state, with where it is unless that is zero: "Open · 70%".
    private func stateText(cover: CoverRules, mode: CoverControlMode) -> String {
        let state = context.presenter.stateText(entity)
        let attribute = CoverRules.attribute(for: mode)
        let value = ((cover.attributes[attribute] as? NSNumber)?.doubleValue ?? 0).rounded()
        guard value != 0 else {
            return state
        }
        return state + DashboardEntityPresenter.separator + format(value, mode: mode)
    }

    /// What the header shows in place of the state while the drawing is dragged: the value under
    /// the finger, or what letting go will do.
    private func dragText(mode: CoverControlMode) -> String? {
        guard let drag else {
            return nil
        }
        guard let swipe = drag.swipe else {
            return format(drag.value, mode: mode)
        }
        guard swipe.passedHalfway else {
            return nil
        }
        return swipe.action == .close ? context.strings.coverClosesOnRelease : context.strings.coverOpensOnRelease
    }

    /// While a value is dragged, where the cover is right now.
    private func dragHint(cover: CoverRules, mode: CoverControlMode) -> String? {
        guard let drag, drag.swipe == nil else {
            return nil
        }
        guard let current = cover.currentValue(mode) else {
            return context.strings.coverCurrentlyUnknown
        }
        return context.strings.coverCurrently(format(current, mode: mode))
    }

    /// While the cover is on its way, where it was asked to go.
    private func requestHint(cover: CoverRules) -> String? {
        guard let request = requests.request, drag == nil else {
            return nil
        }
        guard cover.canSetValue(request.mode) else {
            return request.value != 0 ? context.strings.coverRequestedOpen : context.strings.coverRequestedClosed
        }
        return context.strings.coverRequested(format(request.value, mode: request.mode))
    }

    // MARK: - What the drawing shows

    /// How open the slats are drawn: under the finger while the tilt is dragged, else as the
    /// cover has them. A cover with no tilt has them shut.
    private func tiltOpenness(cover: CoverRules, mode: CoverControlMode) -> Double {
        if mode == .tilt, let drag {
            return cover.tiltOpenness(drag.value)
        }
        guard cover.hasTiltControls else {
            return 0
        }
        // A tilt the cover does not report is drawn half open, as the frontend does.
        let fallback: Double = mode == .tilt && !cover.supports(.setTiltPosition) ? 50 : 0
        return cover.tiltOpenness(cover.currentValue(.tilt) ?? fallback)
    }

    private func swipeActions(cover: CoverRules, mode: CoverControlMode) -> Set<HACoverDrag.Action> {
        var actions: Set<HACoverDrag.Action> = []
        if cover.supports(CoverRules.feature(for: .open, mode: mode)) {
            actions.insert(.open)
        }
        if cover.supports(CoverRules.feature(for: .close, mode: mode)) {
            actions.insert(.close)
        }
        return actions
    }

    // MARK: - Buttons and favourites

    private func buttons(cover: CoverRules, mode: CoverControlMode) -> [HAMoreInfoCoverButton] {
        [CoverAction.open, .stop, .close]
            .filter { cover.supports(CoverRules.feature(for: $0, mode: mode)) }
            .map { action in
                HAMoreInfoCoverButton(
                    id: action.rawValue,
                    icon: icon(for: action, cover: cover, mode: mode),
                    title: title(for: action),
                    label: label(for: action, mode: mode),
                    isDisabled: !cover.canPerform(action, mode: mode)
                ) {
                    perform(action, mode: mode)
                }
            }
    }

    private func icon(for action: CoverAction, cover: CoverRules, mode: CoverControlMode) -> MaterialDesignIcons {
        switch (mode, action) {
        case (_, .stop): .stopIcon
        case (.position, .open): DeviceClass.coverOpenIcon(cover.deviceClass)
        case (.position, .close): DeviceClass.coverCloseIcon(cover.deviceClass)
        case (.tilt, .open): .arrowTopRightIcon
        case (.tilt, .close): .arrowBottomLeftIcon
        }
    }

    private func title(for action: CoverAction) -> String {
        switch action {
        case .open: context.strings.coverOpen
        case .stop: context.strings.coverStop
        case .close: context.strings.coverClose
        }
    }

    private func label(for action: CoverAction, mode: CoverControlMode) -> String {
        switch (mode, action) {
        case (_, .stop): context.strings.coverStopLabel
        case (.position, .open): context.strings.coverOpenLabel
        case (.position, .close): context.strings.coverCloseLabel
        case (.tilt, .open): context.strings.coverOpenTiltLabel
        case (.tilt, .close): context.strings.coverCloseTiltLabel
        }
    }

    /// The favourites the cover saves, or the ones every cover starts with.
    private func favorites(cover: CoverRules, mode: CoverControlMode) -> [HAMoreInfoFavoritePosition] {
        let current = cover.currentValue(mode)
        let feature = EntityFavorites.positionsFeature(mode == .tilt ? .tiltPositions : .positions, domain: .cover)
        return (feature?.positions(settings: settings) ?? []).map { position in
            let title = FavoritePositionsFeature.text(position)
            return HAMoreInfoFavoritePosition(
                id: FavoritePositionsFeature.id(position),
                title: title,
                label: mode == .tilt
                    ? context.strings.coverSetTiltPosition(title)
                    : context.strings.coverSetPosition(title),
                isActive: current == position
            ) {
                set(position, mode: mode)
            }
        }
    }

    // MARK: - Acting

    private func set(_ value: Double, mode: CoverControlMode) {
        let field = mode == .tilt ? "tilt_position" : "position"
        context.callService(
            domain: .cover,
            service: mode == .tilt ? .setCoverTiltPosition : .setCoverPosition,
            entityId: entity.entityId,
            data: [field: .number(value)]
        )
        requests.didSend(value: value, mode: mode, cover: cover)
    }

    private func perform(_ action: CoverAction, mode: CoverControlMode) {
        context.callService(
            domain: .cover,
            service: CoverRules.service(for: action, mode: mode),
            entityId: entity.entityId
        )
        requests.didSend(action, mode: mode, cover: cover)
    }
}

#Preview {
    if let entity = DashboardPreviewFixtures.context.states.entity("cover.blinds") {
        DashboardMoreInfoCoverView(entity: entity, now: Date())
            .padding()
            .environmentObject(DashboardPreviewFixtures.context)
    }
}
