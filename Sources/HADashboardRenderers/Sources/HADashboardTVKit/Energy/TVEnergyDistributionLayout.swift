#if os(tvOS)
import SwiftUI

/// Where the circles of the energy distribution are, and the lines between them: the frontend's card, on a
/// sheet of its own size that is then scaled to the card.
struct TVEnergyDistributionLayout {
    enum Node: Hashable, CaseIterable {
        case lowCarbon
        case solar
        case gas
        case water
        case grid
        case home
        case battery
    }

    /// A line, and what flows along it.
    struct Line: Identifiable {
        let id: String
        let color: EnergySourcesTableCategory
        let path: Path
    }

    static let radius: CGFloat = 68
    static let width: CGFloat = 834

    let nodes: Set<Node>

    /// There is gas over the home, and water where there is no gas.
    private var hasTop: Bool {
        !nodes.isDisjoint(with: [.lowCarbon, .solar, .gas]) || nodes.contains(.water)
    }

    private var waterIsUnder: Bool {
        nodes.contains(.water) && nodes.contains(.gas)
    }

    private var hasBottom: Bool {
        nodes.contains(.battery) || waterIsUnder
    }

    /// The circles are in rows of 180 points, of which the first and the last are only there when they have one.
    private var middle: CGFloat {
        hasTop ? 262 : 82
    }

    var height: CGFloat {
        middle + (hasBottom ? 228 : 82)
    }

    func center(of node: Node) -> CGPoint {
        let (left, centre, right): (CGFloat, CGFloat, CGFloat) = (110, 417, 724)
        return switch node {
        case .lowCarbon: CGPoint(x: left, y: middle - 180)
        case .solar: CGPoint(x: centre, y: middle - 180)
        case .gas: CGPoint(x: right, y: middle - 180)
        case .water: CGPoint(x: right, y: waterIsUnder ? middle + 158 : middle - 180)
        case .grid: CGPoint(x: left, y: middle)
        case .home: CGPoint(x: right, y: middle)
        case .battery: CGPoint(x: centre, y: middle + 136)
        }
    }

    // MARK: - Lines

    /// The line something flows along, from where the frontend's dots start. `nil` when one of its ends is not
    /// there.
    func path(of flow: EnergyDistributionFlow) -> Path? {
        let ends: (Node, Node) = switch flow {
        case .solarToGrid: (.solar, .grid)
        case .solarToHome: (.solar, .home)
        case .gridToHome, .homeToGrid: (.grid, .home)
        case .solarToBattery: (.solar, .battery)
        case .batteryToHome: (.battery, .home)
        case .gridToBattery, .batteryToGrid: (.battery, .grid)
        }
        guard nodes.contains(ends.0), nodes.contains(ends.1) else {
            return nil
        }
        let r = Self.radius
        let (grid, home, solar, battery) = (
            center(of: .grid), center(of: .home), center(of: .solar), center(of: .battery)
        )
        return Path { path in
            switch flow {
            case .solarToHome:
                path.move(to: CGPoint(x: solar.x, y: solar.y + r))
                path.addLine(to: CGPoint(x: solar.x, y: middle - 92))
                path.addQuadCurve(
                    to: CGPoint(x: solar.x + 83, y: middle - 18),
                    control: CGPoint(x: solar.x, y: middle - 18)
                )
                path.addLine(to: CGPoint(x: home.x - r, y: middle - 18))
            case .solarToGrid:
                path.move(to: CGPoint(x: solar.x - 17, y: solar.y + r - 2))
                path.addLine(to: CGPoint(x: solar.x - 17, y: middle - 92))
                path.addQuadCurve(
                    to: CGPoint(x: solar.x - 97, y: middle - 18),
                    control: CGPoint(x: solar.x - 17, y: middle - 18)
                )
                path.addLine(to: CGPoint(x: grid.x + r, y: middle - 18))
            case .gridToHome, .homeToGrid:
                path.move(to: CGPoint(x: grid.x + r, y: middle))
                path.addLine(to: CGPoint(x: home.x - r, y: middle))
            case .solarToBattery:
                path.move(to: CGPoint(x: solar.x - 8, y: solar.y + r))
                path.addLine(to: CGPoint(x: solar.x - 8, y: battery.y - r))
            case .batteryToHome:
                path.move(to: CGPoint(x: battery.x + 8, y: battery.y - r))
                path.addQuadCurve(
                    to: CGPoint(x: battery.x + 83, y: middle + 18),
                    control: CGPoint(x: battery.x + 8, y: middle + 18)
                )
                path.addLine(to: CGPoint(x: home.x - r, y: middle + 18))
            case .gridToBattery, .batteryToGrid:
                path.move(to: CGPoint(x: battery.x - 24, y: battery.y - r + 4))
                path.addQuadCurve(
                    to: CGPoint(x: battery.x - 99, y: middle + 18),
                    control: CGPoint(x: battery.x - 24, y: middle + 18)
                )
                path.addLine(to: CGPoint(x: grid.x + r, y: middle + 18))
            }
        }
    }

    /// From gas or water to the home, or from what is low in carbon to the grid.
    func path(from node: Node) -> Path? {
        guard nodes.contains(node) else {
            return nil
        }
        let start = center(of: node)
        let end = center(of: node == .lowCarbon ? .grid : .home)
        guard node == .lowCarbon || node == .gas || node == .water else {
            return nil
        }
        let down: CGFloat = end.y > start.y ? 1 : -1
        return Path { path in
            path.move(to: CGPoint(x: start.x, y: start.y + down * Self.radius))
            path.addLine(to: CGPoint(x: end.x, y: end.y - down * Self.radius))
        }
    }

    static func color(of flow: EnergyDistributionFlow) -> EnergySourcesTableCategory {
        switch flow {
        case .solarToGrid, .homeToGrid, .batteryToGrid: .gridReturn
        case .solarToHome: .solar
        case .gridToHome: .gridConsumption
        case .solarToBattery, .gridToBattery: .batteryIn
        case .batteryToHome: .batteryOut
        }
    }
}
#endif
