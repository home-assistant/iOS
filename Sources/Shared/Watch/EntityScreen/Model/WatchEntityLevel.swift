import Foundation

/// The one value the Digital Crown and a drag change on a screen.
public struct WatchEntityLevel: Equatable {
    public enum Kind: Equatable {
        case brightness
        case fanSpeed
        case coverPosition
        case coverTilt
        case valvePosition
        case humidity
        case volume
        case number
        case temperature
        case temperatureLow
        case temperatureHigh
    }

    public var kind: Kind
    public var value: Double
    public var range: ClosedRange<Double>
    public var step: Double
    /// Whether the fill grows as the value falls: a blind covers more as its position goes to 0.
    public var isInverted: Bool
    /// Whether a drag over the screen sets it. Not where the fill doesn't show the value, as on a
    /// thermostat: there only the crown and the buttons do.
    public var isDraggable: Bool

    public init(
        kind: Kind,
        value: Double,
        range: ClosedRange<Double>,
        step: Double,
        isInverted: Bool = false,
        isDraggable: Bool = true
    ) {
        self.kind = kind
        self.value = value
        self.range = range
        self.step = step
        self.isInverted = isInverted
        self.isDraggable = isDraggable
    }

    /// The value at a place on the screen, 0 at the fill's origin and 1 across from it, on a step.
    public func value(atFill fill: Double) -> Double {
        let fraction = min(max(isInverted ? 1 - fill : fill, 0), 1)
        let raw = range.lowerBound + (range.upperBound - range.lowerBound) * fraction
        return snapped(raw)
    }

    /// The value moved by a number of steps, kept in range.
    public func value(steppedBy steps: Double) -> Double {
        snapped(value + steps * step)
    }

    private func snapped(_ raw: Double) -> Double {
        guard step > 0 else { return min(max(raw, range.lowerBound), range.upperBound) }
        let stepped = range.lowerBound + ((raw - range.lowerBound) / step).rounded() * step
        return min(max(stepped, range.lowerBound), range.upperBound)
    }
}
