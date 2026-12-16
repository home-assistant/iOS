import Shared
import SwiftUI

/// The `light` card: a light's icon, which toggles it, inside the ring that dims it, over its name.
struct DashboardLightCardView: View {
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject private var entity: DashboardEntityObservable
    @StateObject private var control = DashboardControlValue()

    private let card: HADashboardLightCard

    init(card: HADashboardLightCard, entity: DashboardEntityObservable) {
        self.card = card
        self.entity = entity
    }

    /// The colour modes of a light that has no brightness to set.
    private static let modesWithoutBrightness: Set<String> = ["onoff", "unknown"]

    var body: some View {
        let presenter = context.presenter
        let state = entity.entity
        let attributes = state?.attributes.dictionary ?? [:]
        let modes = Set(attributes["supported_color_modes"] as? [String] ?? [])
        // Brightness is 0 to 255 on the wire and a percentage on the ring. A light that is off has
        // none, and reads as the least the ring goes down to.
        let brightness = state?.state == "on"
            ? (attributes["brightness"] as? NSNumber).map { ($0.doubleValue / 255 * 100).rounded() }
            : nil
        HALightCard(
            name: presenter.text(card.name, defaultParts: [], entityId: card.entity, entity: state)
                ?? presenter.name(entityId: card.entity, entity: state),
            icon: presenter.icon(entityId: card.entity, entity: state, override: card.icon),
            // A light that is off is the colour of an icon that stands for no state, not greyed
            // out: the card is still its switch.
            color: state?.state == "off" ? FrontendColors.stateIconColor.color : presenter.color(entity: state),
            // The frontend only says what the light is doing when it cannot be reached.
            secondary: state.flatMap { $0.state == "unavailable" ? presenter.stateText($0) : nil },
            onTap: { context.run(card.tapAction, entityId: card.entity, fallback: .toggle) },
            onMore: { context.run(.moreInfo(entityId: card.entity)) },
            brightness: state == nil || modes.isSubset(of: Self.modesWithoutBrightness) ? nil : Binding(
                get: { control.value },
                set: { newValue in
                    control.set(newValue) { value in
                        context.callService(
                            domain: "light",
                            service: "turn_on",
                            entityId: card.entity,
                            data: ["brightness_pct": .number(value)]
                        )
                    }
                }
            )
        )
        .onAppear { control.sync(brightness ?? 1) }
        .onChange(of: brightness) { control.sync($0 ?? 1) }
    }
}

#Preview {
    DashboardCardView(card: DashboardPreviewFixtures.card(yaml: "type: light\nentity: light.ceiling"))
        .padding()
        .environmentObject(DashboardPreviewFixtures.context)
}
