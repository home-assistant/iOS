import SwiftUI

/// A light's colours as a ring of buttons, the last of which opens the wheel.
public struct WatchEntityColorPresetsView: View {
    let colors: WatchEntityColors
    let onPreset: (WatchEntityColors.Preset) -> Void
    let onWheel: () -> Void
    let onTemperature: () -> Void

    public init(
        colors: WatchEntityColors,
        onPreset: @escaping (WatchEntityColors.Preset) -> Void,
        onWheel: @escaping () -> Void,
        onTemperature: @escaping () -> Void
    ) {
        self.colors = colors
        self.onPreset = onPreset
        self.onWheel = onWheel
        self.onTemperature = onTemperature
    }

    public var body: some View {
        GeometryReader { proxy in
            let scale = WatchEntityScreenView.scale(forWidth: proxy.size.width)
            let slots = slots
            let center = CGPoint(x: proxy.size.width / 2, y: proxy.size.height / 2)
            let diameter = (slots.count > 6 ? 40 : 52) * scale
            let radius = (slots.count > 6 ? 66 : 58) * scale
            ZStack {
                ForEach(slots.indices, id: \.self) { index in
                    let angle = Double(index) / Double(max(slots.count, 1)) * 2 * .pi - .pi / 2
                    slot(slots[index])
                        .frame(width: diameter, height: diameter)
                        .position(
                            x: center.x + CGFloat(cos(angle)) * radius,
                            y: center.y + CGFloat(sin(angle)) * radius
                        )
                }
            }
        }
    }

    private enum Slot {
        case preset(WatchEntityColors.Preset)
        case wheel
        case temperature
    }

    private var slots: [Slot] {
        colors.presets.map(Slot.preset)
            + (colors.temperatureRange == nil ? [] : [.temperature])
            + (colors.supportsWheel ? [.wheel] : [])
    }

    @ViewBuilder
    private func slot(_ slot: Slot) -> some View {
        switch slot {
        case let .preset(preset):
            WatchEntityColorPresetButton(preset: preset, onPreset: onPreset)
        case .wheel:
            Button(action: onWheel) {
                WatchEntityColorWheel()
            }
            .buttonStyle(.plain)
            .accessibilityLabel(Text(verbatim: L10n.Component.Light.color))
        case .temperature:
            Button(action: onTemperature) {
                Circle().fill(LinearGradient(
                    colors: WatchEntityColorTemperatureView.gradient,
                    startPoint: .leading,
                    endPoint: .trailing
                ))
            }
            .buttonStyle(.plain)
            .accessibilityLabel(Text(verbatim: L10n.Component.Light.colorTemperature))
        }
    }
}

#Preview {
    WatchEntityColorPresetsView(
        colors: .init(
            presets: [
                .init(id: 0, name: "2000 K", color: .orange, command: WatchEntityColors.command(kelvin: 2000)),
                .init(
                    id: 1,
                    name: "4000 K",
                    color: .white,
                    isSelected: true,
                    command: WatchEntityColors.command(kelvin: 4000)
                ),
                .init(id: 2, name: "6500 K", color: .blue, command: WatchEntityColors.command(kelvin: 6500)),
            ],
            supportsWheel: true,
            temperatureRange: 2000 ... 6500
        ),
        onPreset: { _ in },
        onWheel: {},
        onTemperature: {}
    )
    .frame(width: 208, height: 200)
    .background(.black)
}
