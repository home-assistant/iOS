import SwiftUI

/// The `humidifier` card: a humidifier's name over the dial of the humidity it aims at, with the
/// card's features under it. The dial is the one its details have, as in the frontend's
/// `hui-humidifier-card` (`ha-state-control-humidifier-humidity` with its secondary line).
struct DashboardHumidifierCardView: View {
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject private var entity: DashboardEntityObservable
    @StateObject private var target = DashboardControlValue(delay: .seconds(1))

    private let card: HADashboardHumidifierCard

    init(card: HADashboardHumidifierCard, entity: DashboardEntityObservable) {
        self.card = card
        self.entity = entity
    }

    var body: some View {
        if let humidifier = entity.entity {
            let presenter = context.presenter
            let attributes = DashboardEntityAttributes(humidifier)
            let isUnavailable = humidifier.state == Domain.State.unavailable.rawValue
            let isActive = presenter.isActive(humidifier)
            let humidity = attributes.number("humidity")
            let current = attributes.number("current_humidity")
            let showsCurrentAsPrimary = card.showsCurrentAsPrimary == true && current != nil
            let color = presenter.color(entity: humidifier)
            let action = HumidifierAction(value: attributes.string("action"))
            let scale = HACircularSliderScale(
                min: attributes.number("min_humidity") ?? 0,
                max: max(attributes.number("max_humidity") ?? 100, (attributes.number("min_humidity") ?? 0) + 1),
                step: HumidifierTargetHumidity.step
            )
            // What it is doing; or, when a number is in the middle, the state it is in.
            let label: String? = if isUnavailable {
                presenter.stateText(humidifier)
            } else if let action, action != .off {
                presenter.attributeText("action", of: humidifier).leadingCapitalized
            } else if showsCurrentAsPrimary || humidity != nil {
                presenter.stateText(humidifier)
            } else {
                nil
            }
            let labelColor = action?.isWorking == true && isActive ? color : nil
            // The reading under the target, or the target under the reading.
            let secondary: String? = if showsCurrentAsPrimary {
                humidity.map { _ in "\(presenter.format(target.value))%" }
            } else {
                current.map { "\(presenter.format($0))%" }
            }
            DashboardDialCard(
                title: presenter.text(card.name, defaultParts: [], entityId: card.entity, entity: humidifier)
                    ?? presenter.name(entityId: card.entity, entity: humidifier),
                entity: entity,
                entityId: card.entity,
                features: card.features
            ) { diameter in
                if humidity != nil, !isUnavailable {
                    HAStateControlCircularSlider(
                        value: Binding(
                            get: { target.value },
                            set: { newValue in
                                target.set(newValue) { humidity in
                                    context.callService(
                                        domain: .humidifier,
                                        service: .setHumidity,
                                        entityId: card.entity,
                                        data: HumidifierTargetHumidity.data(humidity.rounded())
                                    )
                                }
                            }
                        ),
                        scale: scale,
                        // A dehumidifier works down from the top, so the ring fills from the end.
                        mode: attributes.string("device_class") == "dehumidifier" ? .end : .start,
                        current: current,
                        color: color,
                        isInactive: !isActive,
                        label: label,
                        labelColor: labelColor,
                        secondary: secondary,
                        secondaryIcon: showsCurrentAsPrimary ? .thermostatIcon : .waterPercentIcon,
                        unit: "%",
                        unitPosition: .bottom,
                        fractionLength: showsCurrentAsPrimary ? Self.fractionLength(of: current) : 0,
                        primaryValue: showsCurrentAsPrimary ? current : nil,
                        diameter: diameter
                    )
                } else {
                    // No target, or nothing to reach it with: the dial stays, around its state.
                    HAStateControlCircularSlider(
                        state: isUnavailable ? nil : presenter.stateText(humidifier),
                        scale: scale,
                        current: current,
                        color: color,
                        isInactive: !isActive,
                        isDisabled: isUnavailable,
                        label: label,
                        labelColor: labelColor,
                        secondary: secondary,
                        secondaryIcon: .waterPercentIcon,
                        diameter: diameter
                    )
                }
            }
            .onAppear { target.sync(humidity ?? scale.min) }
            .onChange(of: humidity) { target.sync($0 ?? scale.min) }
        } else {
            HAMessageCard(header: card.entity, message: context.strings.entityNotFound)
        }
    }

    /// A reading's decimals, at most one: `maximumFractionDigits: 1`.
    private static func fractionLength(of value: Double?) -> Int {
        guard let value else {
            return 0
        }
        return value.rounded() == value ? 0 : 1
    }
}

#Preview {
    DashboardCardView(card: DashboardPreviewFixtures.card(yaml: "type: humidifier\nentity: humidifier.bedroom"))
        .padding()
        .environmentObject(DashboardPreviewFixtures.context)
}
