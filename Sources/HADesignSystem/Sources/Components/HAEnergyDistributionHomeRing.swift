#if !os(watchOS)
import Foundation

/// How the ring around the home circle of an ``HAEnergyDistributionCard`` is split: each source's
/// share of what the home used, as a fraction of the whole ring (`0...1`). The frontend's
/// `computeEnergyDistributionHomeCircleArcs`, divided by the circumference.
///
/// The ring is drawn only when `solar` or `lowCarbon` is set; otherwise the home gets a plain
/// border in the primary colour, as in the frontend. Leave a share `nil` for a source that is not
/// configured, and `0` for one that is but gave nothing.
public struct HAEnergyDistributionHomeRing: Equatable, Sendable {
    public var solar: Double?
    public var battery: Double?
    public var lowCarbon: Double?
    /// Grid energy, or only its high-carbon part when `lowCarbon` is set.
    public var grid: Double?

    public init(solar: Double? = nil, battery: Double? = nil, lowCarbon: Double? = nil, grid: Double? = nil) {
        self.solar = solar
        self.battery = battery
        self.lowCarbon = lowCarbon
        self.grid = grid
    }

    /// Whether the frontend swaps the home's border for the ring.
    var isDrawn: Bool {
        solar != nil || lowCarbon != nil
    }

    /// The arcs in drawing order, each as `(from, to)` along a circle that starts at three o'clock
    /// and runs clockwise. Grid starts at three o'clock; solar ends there; battery and low-carbon
    /// sit before solar, counter-clockwise — the frontend's dash offsets.
    var arcs: [(kind: Kind, from: Double, to: Double)] {
        let solar = solar ?? 0
        let battery = battery ?? 0
        let lowCarbon = lowCarbon ?? 0
        var result: [(Kind, Double, Double)] = []
        if self.solar != nil {
            result.append((.solar, 1 - solar, 1))
        }
        if battery > 0 {
            result.append((.battery, 1 - solar - battery, 1 - solar))
        }
        if lowCarbon > 0 {
            result.append((.lowCarbon, 1 - solar - battery - lowCarbon, 1 - solar - battery))
        }
        if let grid {
            result.append((.grid, 0, grid))
        }
        return result.map { (kind: $0.0, from: max($0.1, 0), to: min(max($0.2, 0), 1)) }
    }

    enum Kind {
        case solar
        case battery
        case lowCarbon
        case grid
    }
}

extension HAEnergyDistributionHomeRing: FrontendComponent {
    public static var frontendComponentName: String { "hui-energy-distribution-card" }
    public static var frontendComponentVersion: String { "2026-11-25" }
}

#endif
