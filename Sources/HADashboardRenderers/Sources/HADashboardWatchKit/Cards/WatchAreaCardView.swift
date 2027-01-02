#if os(watchOS)
import HADashboardKit
import HAIconicKit
import SwiftUI

/// An area: its icon, its name, and the readings the card asks for. Tapping it goes into the area.
struct WatchAreaCardView: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.dashboardTheme) private var theme
    @Environment(\.watchDashboardNavigation) private var navigation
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
        WatchCompactTile(
            icon: MaterialDesignIcons(serversideValueNamed: area?.icon ?? "", fallback: .textureBoxIcon),
            color: theme.color(named: card.color) ?? theme.color(.icon),
            primary: card.name ?? area?.name ?? context.strings.areaNotFound,
            secondary: readings.isEmpty ? nil : readings.joined(separator: DashboardEntityPresenter.separator),
            staleLabel: shown.contains(where: \.isStale) ? context.strings.staleState : nil,
            onTap: navigation.isAvailable(card.tapAction) ? { context.run(card.tapAction) } : nil
        )
        .updatesEntities(shown.map(\.entityId))
    }

    /// The entities the readings are of.
    private var shown: [DashboardEntityObservable] {
        card.sensorClasses.compactMap { sensorClass in
            switch DeviceClass(rawValue: sensorClass) {
            case .temperature: temperature
            case .humidity: humidity
            default: nil
            }
        }
    }
}

#Preview {
    if let card = HADashboardAreaCard(value: [
        "area": "kitchen",
        "name": "Kitchen",
        "sensor_classes": ["temperature"],
    ]) {
        WatchAreaCardView(
            card: card,
            temperature: WatchDashboardPreviewFixtures.context.states.observable(for: "sensor.temperature"),
            humidity: WatchDashboardPreviewFixtures.context.states.observable(for: "")
        )
        .environmentObject(WatchDashboardPreviewFixtures.context)
    }
}
#endif
