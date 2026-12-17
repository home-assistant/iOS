import HAKit
import SwiftUI

/// The details of a light: its switch, and the brightness, colour and colour temperature it
/// supports. The app's side of the frontend's `more-info-light`.
struct DashboardMoreInfoLightView: View {
    @EnvironmentObject private var context: DashboardContext
    @StateObject private var brightness = DashboardControlValue()
    @StateObject private var hue = DashboardControlValue()
    @StateObject private var saturation = DashboardControlValue()
    @StateObject private var kelvin = DashboardControlValue()

    let entity: HAEntity
    let now: Date

    /// The colour modes a light draws its colour wheel for.
    private static let effectFeature = 4

    var body: some View {
        let attributes = DashboardEntityAttributes(entity)
        let isOn = entity.state == "on"
        let hasSettings = context.presenter.hass.context(of: entity.entityId).entry != nil
        let modes = LightColorMode.modes(from: attributes.strings("supported_color_modes"))
        let currentBrightness = isOn ? attributes.number("brightness").map { ($0 / 255 * 100).rounded() } : nil
        let hsColor = attributes.numbers("hs_color")
        let currentKelvin = attributes.number("color_temp_kelvin")
        let minKelvin = attributes.number("min_color_temp_kelvin") ?? HAColorTemperature.defaultMinKelvin
        let maxKelvin = attributes.number("max_color_temp_kelvin") ?? HAColorTemperature.defaultMaxKelvin
        let supportsColor = modes.supportColor
        let turnOn: ([String: HADashboardValue]) -> Void = { data in
            context.callService(domain: .light, service: .turnOn, entityId: entity.entityId, data: data)
        }
        let sendColor: () -> Void = {
            turnOn(["hs_color": .array([.number(hue.value.rounded()), .number((saturation.value * 100).rounded())])])
        }
        let effects = attributes.strings("effect_list")
        HAMoreInfoLight(
            state: context.presenter.text(
                nil,
                defaultParts: DashboardEntityPresenter.defaultStateParts(forDomain: "light"),
                entityId: entity.entityId,
                entity: entity
            ) ?? context.presenter.stateText(entity),
            lastChanged: entity.lastChanged,
            now: now,
            isOn: Binding(
                get: { isOn },
                set: { context.callService(
                    domain: .light,
                    service: $0 ? .turnOn : .turnOff,
                    entityId: entity.entityId
                ) }
            ),
            color: context.presenter.color(entity: entity),
            brightness: !modes.supportBrightness ? nil : Binding(
                get: { brightness.value },
                set: { newValue in
                    brightness.set(newValue) { turnOn(["brightness_pct": .number($0)]) }
                }
            ),
            hue: supportsColor ? Binding(
                get: { hue.value },
                set: { newValue in
                    hue.set(newValue) { _ in sendColor() }
                }
            ) : nil,
            saturation: supportsColor ? Binding(
                get: { saturation.value },
                set: { newValue in
                    saturation.set(newValue) { _ in sendColor() }
                }
            ) : nil,
            colorTemperature: modes.contains(.colorTemperature) ? Binding(
                get: { kelvin.value },
                set: { newValue in
                    kelvin.set(newValue) { turnOn(["color_temp_kelvin": .number($0.rounded())]) }
                }
            ) : nil,
            kelvinRange: minKelvin ... max(maxKelvin, minKelvin),
            onSetWhite: modes.contains(.white) ? { turnOn(["white": .bool(true)]) } : nil,
            isUnavailable: entity.state == "unavailable",
            // The light's saved favourites are in the entity's settings, which the frontend's
            // dialog edits; without them these are the ones every light starts with. A light
            // with no settings, such as a group of lights standing in for one, has none.
            favoriteColors: (hasSettings ? LightFavoriteColor.defaults(
                supportsColorTemperature: modes.contains(.colorTemperature),
                supportsColor: supportsColor,
                kelvinRange: minKelvin ... max(maxKelvin, minKelvin)
            ) : []).enumerated().map { index, favorite in
                HAMoreInfoFavoriteColor(
                    id: favorite.id,
                    color: favorite.color,
                    isPale: favorite.isPale,
                    label: context.strings.lightFavoriteColor(index + 1)
                ) {
                    turnOn(favorite.serviceData)
                }
            },
            selects: attributes.supports(Self.effectFeature) && !effects.isEmpty ? [
                HAMoreInfoSelect(
                    id: "effect",
                    label: context.strings.effect,
                    icon: .creationIcon,
                    options: effects.map { HAControlSelectOption(id: $0, label: $0) },
                    selection: Binding(
                        get: { attributes.string("effect") },
                        set: { effect in
                            if let effect {
                                turnOn(["effect": .string(effect)])
                            }
                        }
                    ),
                    isDisabled: !isOn
                ),
            ] : []
        )
        .onAppear {
            brightness.sync(currentBrightness ?? 0)
            hue.sync(hsColor.first ?? 0)
            saturation.sync((hsColor.dropFirst().first ?? 0) / 100)
            kelvin.sync(currentKelvin ?? minKelvin)
        }
        .onChange(of: currentBrightness) { brightness.sync($0 ?? 0) }
        .onChange(of: hsColor) { color in
            hue.sync(color.first ?? 0)
            saturation.sync((color.dropFirst().first ?? 0) / 100)
        }
        .onChange(of: currentKelvin) { kelvin.sync($0 ?? minKelvin) }
    }
}

#Preview {
    if let entity = DashboardPreviewFixtures.context.states.entity("light.ceiling") {
        DashboardMoreInfoLightView(entity: entity, now: Date())
            .padding()
            .environmentObject(DashboardPreviewFixtures.context)
    }
}
