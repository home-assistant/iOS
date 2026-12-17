import Foundation

/// How a light can be set: the frontend's `LightColorMode`. A light lists the ones it supports.
public enum LightColorMode: String, CaseIterable {
    case onOff = "onoff"
    case brightness
    case colorTemperature = "color_temp"
    case hs
    case xy
    case rgb
    case rgbw
    case rgbww
    case white
    case unknown

    /// - Parameter mode: a mode as the server sends it. One this app does not know is `unknown`.
    public init(mode: String) {
        self = LightColorMode(rawValue: mode) ?? .unknown
    }

    /// Whether the mode sets a colour.
    public var isColor: Bool {
        switch self {
        case .hs, .xy, .rgb, .rgbw, .rgbww: return true
        case .onOff, .brightness, .colorTemperature, .white, .unknown: return false
        }
    }

    /// Whether a light in this mode can be dimmed.
    public var hasBrightness: Bool {
        switch self {
        case .onOff, .unknown: return false
        case .brightness, .colorTemperature, .hs, .xy, .rgb, .rgbw, .rgbww, .white: return true
        }
    }

    /// The modes a light lists under `supported_color_modes`.
    public static func modes(from attribute: Any?) -> Set<LightColorMode> {
        Set((attribute as? [String] ?? []).map(LightColorMode.init(mode:)))
    }
}

public extension Set<LightColorMode> {
    /// Whether a light with these modes can be dimmed: one that lists none cannot.
    var supportBrightness: Bool {
        contains(where: \.hasBrightness)
    }

    var supportColor: Bool {
        contains(where: \.isColor)
    }
}
