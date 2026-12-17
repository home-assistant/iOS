#if !os(watchOS)
import SwiftUI

/// How a cover is drawn and where its handle travels: the frontend's `CoverShape`, one for each
/// kind of cover it has a drawing for.
///
/// Everything is measured in the frontend's 200 by 200 drawing, whose opening is the square from
/// 10 to 190. Whoever draws it scales that to the size it has.
public enum HACoverShape: String, CaseIterable, Sendable {
    /// A plain panel that goes up: what a cover with no drawing of its own gets.
    case panel
    /// A roller shade.
    case roller
    /// A rolling shutter, with its slats and slots.
    case shutter
    /// A sectional garage door.
    case garage
    /// A venetian blind, whose slats gather as it goes up.
    case venetian
    /// An awning, which comes down to open.
    case awning
    /// A curtain, which gathers to the side.
    case curtain
    /// A sliding gate.
    case gate
    /// Slats seen from the front, for a cover's tilt.
    case slats

    /// Which way the cover moves to open.
    enum Opening {
        case up, down, left
    }

    /// The side of the frontend's drawing.
    static let viewBox: CGFloat = 200

    enum Frame {
        static let left: CGFloat = 10
        static let top: CGFloat = 10
        static let right: CGFloat = 190
        static let bottom: CGFloat = 190
        static let width: CGFloat = 180
        static let height: CGFloat = 180
        static let centerX: CGFloat = 100
        static let centerY: CGFloat = 100
        static let rect = CGRect(x: left, y: top, width: width, height: height)
    }

    /// A value from 0 to 100 along a line of the drawing: the frontend's `valueAxis`.
    struct Axis {
        let atEmpty: CGFloat
        let atFull: CGFloat

        func coordinate(at value: Double) -> CGFloat {
            atEmpty + (atFull - atEmpty) * CGFloat(value) / 100
        }

        func value(at coordinate: CGFloat) -> Double {
            Double((coordinate - atEmpty) / (atFull - atEmpty)) * 100
        }
    }

    /// The bottom edge of a cover that rolls up, from the sill to just under its roll.
    static let coverBottom = Axis(atEmpty: Frame.bottom, atFull: Frame.top + 10)
    /// How far above the cover's edge its handle sits.
    private static let handleInset: CGFloat = 2
    static let gateTravel = Frame.width - 28
    static let gateTop = Frame.top + Frame.height * 0.36
    static let gateGround = Frame.bottom - 20
    static let gateLeadingEdge = Axis(atEmpty: Frame.right, atFull: Frame.right - gateTravel)
    static let awningHem = Axis(atEmpty: Frame.top, atFull: Frame.top + Frame.height * 0.9)
    private static let awningMinimumExtent: CGFloat = 8
    static let curtainFreeEdge = Axis(atEmpty: Frame.right, atFull: Frame.left + 22)
    private static let tiltAxis = Axis(atEmpty: Frame.bottom - 16, atFull: Frame.top + 16)

    var opening: Opening {
        switch self {
        case .awning: .down
        case .curtain, .gate: .left
        default: .up
        }
    }

    var isHorizontal: Bool {
        opening == .left
    }

    /// Whether the handle is a ball on a rail at the side rather than a knob on the cover's edge.
    var hasGauge: Bool {
        self == .slats
    }

    /// Where the awning's hem is: it never goes all the way up.
    static func awningHemY(_ value: Double) -> CGFloat {
        max(Frame.top + awningMinimumExtent, awningHem.coordinate(at: value))
    }

    private static func rollingHandleY(_ value: Double) -> CGFloat {
        coverBottom.coordinate(at: value) - handleInset
    }

    /// Where the handle is for a value from 0 to 100.
    func handlePoint(at value: Double) -> CGPoint {
        switch self {
        case .panel, .roller, .shutter, .garage, .venetian:
            CGPoint(x: Frame.centerX, y: Self.rollingHandleY(value))
        case .awning:
            CGPoint(x: Frame.centerX, y: Self.awningHemY(value))
        case .curtain:
            CGPoint(x: Self.curtainFreeEdge.coordinate(at: value), y: Frame.centerY)
        case .gate:
            CGPoint(
                x: Self.gateLeadingEdge.coordinate(at: value),
                y: Self.gateTop + (Self.gateGround - Self.gateTop) / 2
            )
        case .slats:
            CGPoint(x: Frame.right - 14, y: Self.tiltAxis.coordinate(at: value))
        }
    }

    /// The value a point of the drawing stands for. It is not kept between 0 and 100: a drag is
    /// measured as the difference between two of these.
    func value(at point: CGPoint) -> Double {
        switch self {
        case .panel, .roller, .shutter, .garage, .venetian:
            Self.coverBottom.value(at: point.y + Self.handleInset)
        case .awning:
            Self.awningHem.value(at: point.y)
        case .curtain:
            Self.curtainFreeEdge.value(at: point.x)
        case .gate:
            Self.gateLeadingEdge.value(at: point.x)
        case .slats:
            Self.tiltAxis.value(at: point.y)
        }
    }

    /// The line that shows where the cover was asked to go while it is elsewhere. The slats have
    /// none: their rail shows it.
    func targetLine(at value: Double) -> Path? {
        switch self {
        case .panel, .roller, .shutter, .garage, .venetian:
            let y = Self.rollingHandleY(value)
            return Path { path in
                path.move(to: CGPoint(x: Frame.left, y: y))
                path.addLine(to: CGPoint(x: Frame.right, y: y))
            }
        case .awning:
            let bottom = Self.awningHemY(value)
            return Path { path in
                path.move(to: CGPoint(x: Frame.right, y: bottom))
                Self.addAwningScallops(to: &path, bottom: bottom)
            }
        case .curtain:
            let x = Self.curtainFreeEdge.coordinate(at: value)
            return Path { path in
                path.move(to: CGPoint(x: x, y: Frame.top))
                path.addLine(to: CGPoint(x: x, y: Frame.bottom))
            }
        case .gate:
            let x = Self.gateLeadingEdge.coordinate(at: value)
            return Path { path in
                path.move(to: CGPoint(x: x, y: Self.gateTop))
                path.addLine(to: CGPoint(x: x, y: Self.gateGround))
            }
        case .slats:
            return nil
        }
    }

    static let awningScallops = 8

    /// The awning's wavy hem, from its right end to its left.
    static func addAwningScallops(to path: inout Path, bottom: CGFloat) {
        let width = Frame.width / CGFloat(awningScallops)
        for index in stride(from: awningScallops, to: 0, by: -1) {
            path.addQuadCurve(
                to: CGPoint(x: Frame.left + CGFloat(index - 1) * width, y: bottom),
                control: CGPoint(x: Frame.left + (CGFloat(index) - 0.5) * width, y: bottom + 6)
            )
        }
    }
}
#endif
