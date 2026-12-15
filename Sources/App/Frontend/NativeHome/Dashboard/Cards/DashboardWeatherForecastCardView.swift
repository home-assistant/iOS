import Shared
import SwiftUI

/// The `weather-forecast` card: the weather now.
///
/// The forecast under it is a subscription of its own on the server, which is not read here yet,
/// so the card is the current conditions alone.
struct DashboardWeatherForecastCardView: View {
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject private var entity: DashboardEntityObservable

    private let card: LovelaceWeatherForecastCard

    init(card: LovelaceWeatherForecastCard, entity: DashboardEntityObservable) {
        self.card = card
        self.entity = entity
    }

    var body: some View {
        let presenter = context.presenter
        let state = entity.entity
        let attributes = state?.attributes.dictionary ?? [:]
        let temperature = (attributes["temperature"] as? NSNumber)?.doubleValue
        let unit = attributes["temperature_unit"] as? String ?? presenter.temperatureUnit
        let secondary = presenter.text(
            .parts([.attribute(card.secondaryInfoAttribute ?? "humidity")]),
            defaultParts: [],
            entityId: card.entity,
            entity: state
        )
        HAWeatherForecastCard(
            name: presenter.text(card.name, defaultParts: [], entityId: card.entity, entity: state)
                ?? presenter.name(entityId: card.entity, entity: state),
            icon: presenter.icon(entityId: card.entity, entity: state),
            temperature: temperature.map { value in
                "\(DashboardEntityPresenter.format(card.roundsTemperature ? value.rounded() : value)) \(unit)"
            } ?? "",
            condition: state.map(\.localizedState.leadingCapitalized),
            attributes: [secondary].compactMap { $0 }
        )
        .contentShape(Rectangle())
        .onTapGesture {
            context.run(card.tapAction, entityId: card.entity, fallback: .moreInfo(entityId: nil))
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }
}

#Preview {
    DashboardCardView(card: DashboardPreviewFixtures.card(yaml: "type: weather-forecast\nentity: weather.home"))
        .padding()
        .environmentObject(DashboardPreviewFixtures.context)
}
