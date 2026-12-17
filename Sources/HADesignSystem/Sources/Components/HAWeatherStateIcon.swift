#if !os(watchOS)
import SwiftUI

/// The illustration of a weather condition: a sun, a moon, clouds, and what falls from them, in
/// the frontend's colours.
///
/// Frontend counterpart: `getWeatherStateSVG` in `src/data/weather.ts`, a function rather than an
/// element, which is why this names none.
///
/// A condition the frontend has no illustration of draws its glyph instead, as the frontend does.
public struct HAWeatherStateIcon: View {
    private let condition: HAWeatherCondition
    private let isNight: Bool
    private let size: CGFloat

    /// - Parameter isNight: Draws the moon behind the cloud of a partly cloudy sky, for a forecast
    ///   of the night.
    public init(_ condition: HAWeatherCondition, isNight: Bool = false, size: CGFloat = 64) {
        self.condition = condition
        self.isNight = isNight
        self.size = size
    }

    /// The side of the box the frontend draws in.
    private static let viewBox: CGFloat = 17

    // `weatherSVGStyles`.
    private static let sun = Color(red: 0xFD / 255, green: 0xD9 / 255, blue: 0x3C / 255)
    private static let moon = Color(red: 0xFC / 255, green: 0xF4 / 255, blue: 0x97 / 255)
    private static let rain = Color(red: 0x30 / 255, green: 0xB3 / 255, blue: 0xFF / 255)
    private static let cloudBack = Color(red: 0xD4 / 255, green: 0xD4 / 255, blue: 0xD4 / 255)
    private static let cloudFront = Color(red: 0xF9 / 255, green: 0xF9 / 255, blue: 0xF9 / 255)

    /// What the condition is drawn with, back to front.
    private var layers: [(path: String, color: Color)] {
        var layers: [(String, Color)] = []
        switch condition {
        case .sunny: layers.append((HAWeatherStatePaths.sun, Self.sun))
        case .clearNight: layers.append((HAWeatherStatePaths.moon, Self.moon))
        case .partlyCloudy: layers.append((HAWeatherStatePaths.smallDisc, isNight ? Self.moon : Self.sun))
        default: break
        }
        if condition.hasCloud {
            layers.append((HAWeatherStatePaths.cloudBack, Self.cloudBack))
            layers.append((HAWeatherStatePaths.cloudFront, Self.cloudFront))
        }
        if condition.hasRain {
            layers += HAWeatherStatePaths.rain.map { ($0, Self.rain) }
        }
        if condition == .pouring {
            layers += HAWeatherStatePaths.pouring.map { ($0, Self.rain) }
        }
        if condition.hasWind {
            layers += HAWeatherStatePaths.wind.map { ($0, Self.cloudBack) }
        }
        if condition.hasSnow {
            layers += HAWeatherStatePaths.snow.map { ($0, Self.cloudFront) }
        }
        if condition.hasLightning {
            layers.append((HAWeatherStatePaths.lightning, Self.sun))
        }
        return layers
    }

    public var body: some View {
        Group {
            if condition.isIllustrated {
                Canvas { context, canvasSize in
                    context.scaleBy(x: canvasSize.width / Self.viewBox, y: canvasSize.height / Self.viewBox)
                    for layer in layers {
                        context.fill(Path(svgPath: layer.path), with: .color(layer.color))
                    }
                }
            } else {
                MaterialDesignIconsImage(icon: condition.icon, size: size)
                    .foregroundStyle(Color.haPrimary)
            }
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}

#Preview {
    FlowLayout(spacing: DesignSystem.Spaces.one) {
        ForEach(HAWeatherCondition.allCases, id: \.self) { condition in
            HAWeatherStateIcon(condition)
        }
        HAWeatherStateIcon(.partlyCloudy, isNight: true)
    }
    .padding()
    .background(Color.gray.opacity(0.3))
}

#endif
