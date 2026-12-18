#if !os(watchOS)
import SwiftUI

/// Lines between the nodes of an energy diagram, with dots travelling along the ones that carry
/// something. The SVG `.flow` box of the frontend's energy distribution card and the dots
/// `energy-flow-dots` animates over it.
///
/// Paths are given in the SVG's user units. With a `viewBox` they are fitted the way
/// `preserveAspectRatio="xMidYMid slice"` fits them: scaled uniformly until the box is covered,
/// centred, and cut at the edges. Without one they are drawn at one point per unit. Lines are a
/// hairline whatever the scale (`vector-effect: non-scaling-stroke`); a dot is `2 × scale + 4`
/// points wide, as the frontend sizes it. No dot moves when Reduce Motion is on.
public struct HAEnergyFlowCanvas: View {
    /// One stroke of the diagram.
    public struct Line {
        public let id: String
        public let path: Path
        public let color: Color

        public init(id: String, path: Path, color: Color) {
            self.id = id
            self.path = path
            self.color = color
        }
    }

    /// A dot running along a line, start to end (or end to start when `reverse`), forever.
    public struct Dot {
        public let line: String
        public let color: Color
        public let duration: Double
        public let reverse: Bool

        public init(line: String, color: Color, duration: Double, reverse: Bool = false) {
            self.line = line
            self.color = color
            self.duration = duration
            self.reverse = reverse
        }
    }

    @Environment(\.accessibilityReduceMotion) private var reducesMotion
    private let viewBox: CGRect?
    private let lines: [Line]
    private let dots: [Dot]

    public init(viewBox: CGRect? = nil, lines: [Line], dots: [Dot] = []) {
        self.viewBox = viewBox
        self.lines = lines
        self.dots = dots
    }

    public var body: some View {
        TimelineView(.animation(paused: reducesMotion || dots.isEmpty)) { context in
            Canvas { graphics, size in
                let transform: CGAffineTransform
                if let viewBox, viewBox.width > 0, viewBox.height > 0 {
                    let scale = max(size.width / viewBox.width, size.height / viewBox.height)
                    transform = CGAffineTransform(
                        a: scale,
                        b: 0,
                        c: 0,
                        d: scale,
                        tx: (size.width - viewBox.width * scale) / 2 - viewBox.minX * scale,
                        ty: (size.height - viewBox.height * scale) / 2 - viewBox.minY * scale
                    )
                } else {
                    transform = .identity
                }
                for line in lines {
                    graphics.stroke(line.path.applying(transform), with: .color(line.color), lineWidth: 1)
                }
                guard !reducesMotion else { return }
                let time = context.date.timeIntervalSinceReferenceDate
                let dotSize = 2 * transform.a + 4
                for dot in dots where dot.duration > 0 {
                    guard let line = lines.first(where: { $0.id == dot.line }) else { continue }
                    var progress = time.truncatingRemainder(dividingBy: dot.duration) / dot.duration
                    if dot.reverse {
                        progress = 1 - progress
                    }
                    // Trimming measures along the path, so the dot keeps one speed through the
                    // curves, as the frontend's keyframes sampled at equal lengths do.
                    let point = line.path.trimmedPath(from: 0, to: max(progress, 0.0001)).currentPoint
                    guard let center = point?.applying(transform) else { continue }
                    graphics.fill(
                        Path(ellipseIn: CGRect(
                            x: center.x - dotSize / 2,
                            y: center.y - dotSize / 2,
                            width: dotSize,
                            height: dotSize
                        )),
                        with: .color(dot.color)
                    )
                }
            }
        }
        .clipped()
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

#Preview {
    HAEnergyFlowCanvas(
        viewBox: CGRect(x: 0, y: 0, width: 100, height: 100),
        lines: [
            .init(
                id: "grid",
                path: Path { path in
                    path.move(to: CGPoint(x: 0, y: 50))
                    path.addLine(to: CGPoint(x: 100, y: 50))
                },
                color: FrontendColors.energyGridConsumptionColor.color
            ),
            .init(
                id: "solar",
                path: Path { path in
                    path.move(to: CGPoint(x: 53, y: 0))
                    path.addLine(to: CGPoint(x: 53, y: 15))
                    path.addCurve(
                        to: CGPoint(x: 83, y: 50),
                        control1: CGPoint(x: 53, y: 55),
                        control2: CGPoint(x: 63, y: 50)
                    )
                    path.addLine(to: CGPoint(x: 103, y: 50))
                },
                color: FrontendColors.energySolarColor.color
            ),
        ],
        dots: [
            .init(line: "grid", color: FrontendColors.energyGridConsumptionColor.color, duration: 3),
            .init(line: "solar", color: FrontendColors.energySolarColor.color, duration: 2),
        ]
    )
    .frame(width: 194, height: 130)
    .border(.gray)
    .padding()
}

extension HAEnergyFlowCanvas: FrontendComponent {
    public static var frontendComponentName: String { "energy-flow-dots" }
    public static var frontendComponentVersion: String { "2026-11-25" }
}

#endif
