#if os(tvOS)
import SwiftUI

/// An area: its icon, its name, and the readings the card asks for. Selecting it goes into the area.
struct TVAreaCardView: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.dashboardTheme) private var theme
    @ObservedObject private var temperature: DashboardEntityObservable
    @ObservedObject private var humidity: DashboardEntityObservable

    private let card: HADashboardAreaCard

    init(card: HADashboardAreaCard, temperature: DashboardEntityObservable, humidity: DashboardEntityObservable) {
        self.card = card
        self.temperature = temperature
        self.humidity = humidity
    }

    var body: some View {
        let area = context.hass.area(card.area)
        let readings = card.sensorClasses.compactMap { sensorClass -> String? in
            switch DeviceClass(rawValue: sensorClass) {
            case .temperature: temperature.entity.map(context.presenter.stateText)
            case .humidity: humidity.entity.map(context.presenter.stateText)
            default: nil
            }
        }
        TVTile(
            icon: MaterialDesignIcons(serversideValueNamed: area?.icon ?? "", fallback: .textureBoxIcon),
            color: theme.color(named: card.color) ?? theme.color(.icon),
            primary: card.name ?? area?.name ?? context.strings.areaNotFound,
            secondary: readings.isEmpty ? nil : readings.joined(separator: DashboardEntityPresenter.separator),
            action: { context.run(card.tapAction) }
        )
    }
}

#Preview {
    if let card = HADashboardAreaCard(value: [
        "area": "kitchen",
        "name": "Kitchen",
        "sensor_classes": ["temperature"],
    ]) {
        TVAreaCardView(
            card: card,
            temperature: TVDashboardPreviewFixtures.context.states.observable(for: "sensor.temperature"),
            humidity: TVDashboardPreviewFixtures.context.states.observable(for: "")
        )
        .padding(80)
        .environmentObject(TVDashboardPreviewFixtures.context)
    }
}
#endif
