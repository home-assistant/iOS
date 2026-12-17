import Foundation

/// The units the ported code writes or compares itself, as opposed to the ones entities bring.
public enum DisplayUnit: String, CaseIterable, Hashable, Sendable {
    case percent = "%"
    case degree = "°"
    case mired
    case kelvin = "K"
    case kilometers = "km"
    case millimeters = "mm"
    case inches = "in"
    case hectopascals = "hPa"
    case inchesOfMercury = "inHg"
}
