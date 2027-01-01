import SwiftUI

/// An area: the app's side of the frontend's `hui-area-card`.
///
/// The home dashboard uses the compact type, which is a tile: the area's icon, its name and the
/// readings it was asked for. The types with a picture are drawn with ``HAAreaCard``.
struct DashboardAreaCardView: View {
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject private var temperature: DashboardEntityObservable
    @ObservedObject private var humidity: DashboardEntityObservable

    private let card: HADashboardAreaCard

    /// - Parameters:
    ///   - temperature: the area's temperature sensor. An area without one is given the observable
    ///     of an empty entity id, which never has a state.
    ///   - humidity: the same for the area's humidity sensor.
    init(card: HADashboardAreaCard, temperature: DashboardEntityObservable, humidity: DashboardEntityObservable) {
        self.card = card
        self.temperature = temperature
        self.humidity = humidity
    }

    var body: some View {
        let area = context.hass.area(card.area)
        let icon = area?.icon.flatMap { $0.isEmpty ? nil : $0 }
            .map { MaterialDesignIcons(serversideValueNamed: $0, fallback: .textureBoxIcon) } ?? .textureBoxIcon
        // The readings, in the order the card lists its sensor classes.
        let readings: [String] = card.sensorClasses.compactMap { sensorClass in
            switch sensorClass {
            case "temperature":
                return temperature.entity.map(context.presenter.stateText)
            case "humidity":
                return humidity.entity.map(context.presenter.stateText)
            default:
                return nil
            }
        }
        let name = card.name ?? area?.name ?? context.strings.areaNotFound
        let onTap = { context.run(card.tapAction) }
        // The features work the area, not an entity of it.
        let features = DashboardCardFeaturesView(
            features: card.features,
            entity: context.states.observable(for: ""),
            areaId: card.area,
            excludedEntities: card.excludeEntities
        )

        if card.displayType == .compact {
            HATileCard(
                icon: icon,
                // `--tile-color: var(--state-icon-color)` unless the card names a color.
                color: DashboardColor.color(named: card.color) ?? FrontendColors.stateIconColor.color,
                primary: name,
                secondary: readings.isEmpty ? nil : readings.joined(separator: DashboardEntityPresenter.separator),
                vertical: card.isVertical,
                isActive: true,
                onTap: onTap,
                showsIconBackground: false
            ) {
                features
            }
        } else {
            HAAreaCard(
                name: name,
                icon: icon,
                sensors: readings,
                onTap: onTap,
                features: card.features.isEmpty ? nil : AnyView(features)
            )
        }
    }
}

#Preview {
    HStack {
        if let card = DashboardPreviewFixtures.card(type: "area"), case let .area(area) = card.content {
            DashboardAreaCardView(
                card: area,
                temperature: DashboardPreviewFixtures.context.states.observable(for: "sensor.living_room_temperature"),
                humidity: DashboardPreviewFixtures.context.states.observable(for: "")
            )
        }
    }
    .padding()
    .environmentObject(DashboardPreviewFixtures.context)
}
