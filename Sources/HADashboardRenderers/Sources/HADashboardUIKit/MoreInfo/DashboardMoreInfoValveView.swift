import HAKit
import SwiftUI

/// The details of a valve: how far open it is, or its open, stop and close buttons. The app's
/// side of the frontend's `more-info-valve`.
struct DashboardMoreInfoValveView: View {
    @EnvironmentObject private var context: DashboardContext
    @StateObject private var position = DashboardControlValue()

    let entity: HAEntity
    /// The valve's registry entry, which has the favourites it saves. Without it the ones every valve
    /// starts with are shown.
    var settings: HADashboardValue?
    let now: Date

    var body: some View {
        let positions = EntityFavorites.positionsFeature(.positions, domain: .valve)?
            .positions(settings: settings) ?? []
        let valve = ValveRules(state: entity.state, attributes: entity.attributes.dictionary)
        let presenter = context.presenter
        let call: (Service) -> Void = { service in
            context.callService(domain: .valve, service: service, entityId: entity.entityId)
        }
        let setPosition: (Double) -> Void = { value in
            context.callService(
                domain: .valve,
                service: .setValvePosition,
                entityId: entity.entityId,
                data: ["position": .number(value.rounded())]
            )
        }
        let isActive = EntityStateActivity.isActive(entityId: entity.entityId, state: entity.state)
        HAMoreInfoValve(
            state: stateText(valve: valve, isActive: isActive),
            lastChanged: entity.lastChanged,
            now: now,
            color: presenter.color(entity: entity),
            position: valve.supports(.setPosition)
                ? Binding(get: { position.value }, set: { position.set($0, commit: setPosition) })
                : nil,
            buttons: valve.hasButtons && !valve.isOpenCloseOnly ? HAStateControlCoverButtons(
                open: valve.supports(.open) ? HAMoreInfoCommand(
                    id: Service.openValve.rawValue,
                    icon: .valveOpenIcon,
                    label: context.strings.coverOpen,
                    isDisabled: !valve.canOpen
                ) { call(.openValve) } : nil,
                stop: valve.supports(.stop) ? HAMoreInfoCommand(
                    id: Service.stopValve.rawValue,
                    icon: .stopIcon,
                    label: context.strings.coverStop,
                    isDisabled: valve.isUnavailable
                ) { call(.stopValve) } : nil,
                close: valve.supports(.close) ? HAMoreInfoCommand(
                    id: Service.closeValve.rawValue,
                    icon: .valveClosedIcon,
                    label: context.strings.coverClose,
                    isDisabled: !valve.canClose
                ) { call(.closeValve) } : nil
            ) : nil,
            toggle: valve.isOpenCloseOnly
                ? Binding(get: { isActive }, set: { call($0 ? .openValve : .closeValve) })
                : nil,
            favorites: valve.supports(.setPosition) && context.hass.entities[entity.entityId] != nil
                ? positions.map { favorite in
                    let title = FavoritePositionsFeature.text(favorite)
                    return HAMoreInfoFavoritePosition(
                        id: FavoritePositionsFeature.id(favorite),
                        title: title,
                        label: context.strings.coverSetPosition(title),
                        isActive: valve.position == favorite
                    ) {
                        setPosition(favorite)
                    }
                }
                : [],
            isUnavailable: valve.isUnavailable
        )
        .onAppear { position.sync(valve.position ?? 0) }
        .onChange(of: valve.position) { position.sync($0 ?? 0) }
    }

    /// The valve's state, with how far open it is while that is neither nothing nor everything:
    /// "Open · 70%".
    private func stateText(valve: ValveRules, isActive: Bool) -> String {
        let state = context.presenter.stateText(entity)
        guard isActive, let position = valve.position, position != 0, position != 100 else {
            return state
        }
        return state + DashboardEntityPresenter.separator
            + context.presenter.attributeText("current_position", of: entity, value: position.rounded())
    }
}

#Preview {
    if let entity = DashboardPreviewFixtures.context.states.entity("cover.blinds") {
        DashboardMoreInfoValveView(entity: entity, now: Date())
            .padding()
            .environmentObject(DashboardPreviewFixtures.context)
    }
}
