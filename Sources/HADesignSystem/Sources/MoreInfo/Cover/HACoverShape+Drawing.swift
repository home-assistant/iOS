#if !os(watchOS)
import SwiftUI

/// The drawings of each kind of cover: ports of the frontend's `state-control/cover/shapes`.
///
/// A shape draws in three layers, as the frontend's do: what is behind the cover, the cover, and
/// what is in front of it (its headrail, the grass before a gate).
extension HACoverShape {
    /// - Parameters:
    ///   - position: Where the cover is, from 0 (closed) to 100 (open).
    ///   - tiltOpenness: How open its slats are, from 0 to 100.
    ///   - drawsCover: `false` for a cover that does not say where it is: only what does not
    ///     move is drawn.
    func draw(
        in context: inout GraphicsContext,
        position: Double,
        tiltOpenness: Double,
        drawsCover: Bool,
        palette: HACoverDrawingPalette
    ) {
        switch self {
        case .panel:
            guard drawsCover else { return }
            let bottom = Self.coverBottom.coordinate(at: position)
            Self.fabric(in: &context, bottom: bottom, palette: palette)
            Self.bottomBar(in: &context, bottom: bottom, height: 2, palette: palette)
        case .roller, .shutter, .garage:
            if drawsCover {
                let bottom = Self.coverBottom.coordinate(at: position)
                Self.fabric(in: &context, bottom: bottom, palette: palette)
                if self == .shutter {
                    Self.shutterSlats(in: &context, bottom: bottom, position: position, palette: palette)
                } else if self == .garage {
                    Self.garagePanels(in: &context, bottom: bottom, palette: palette)
                }
                Self.bottomBar(in: &context, bottom: bottom, height: 4, palette: palette)
            }
            Self.headrail(in: &context, height: 10.4, palette: palette)
        case .venetian:
            if drawsCover {
                Self.venetian(in: &context, position: position, tiltOpenness: tiltOpenness, palette: palette)
            }
            Self.headrail(in: &context, height: 8.8, palette: palette)
        case .awning:
            if drawsCover {
                Self.awning(in: &context, position: position, palette: palette)
            }
            Self.headrail(in: &context, height: 10.4, palette: palette)
        case .curtain:
            if drawsCover {
                Self.curtain(in: &context, position: position, palette: palette)
            }
            Self.headrail(in: &context, height: 6.4, palette: palette)
        case .gate:
            if drawsCover {
                Self.gate(in: &context, position: position, palette: palette)
            }
            Self.grass(in: &context, palette: palette)
        case .slats:
            guard drawsCover else { return }
            let pitch: CGFloat = 12
            let count = Int(Frame.height / pitch)
            let thickness = max(1.2, (pitch - 1) * (1 - CGFloat(tiltOpenness) / 100))
            for index in 0 ..< count {
                Self.slat(
                    in: &context,
                    top: Frame.top + CGFloat(index) * pitch + (pitch - thickness) / 2,
                    thickness: thickness,
                    palette: palette
                )
            }
        }
    }

    // MARK: - Parts the shapes share

    private static func band(_ top: CGFloat, _ height: CGFloat) -> Path {
        Path(CGRect(x: Frame.left, y: top, width: Frame.width, height: height))
    }

    private static func fabric(in context: inout GraphicsContext, bottom: CGFloat, palette: HACoverDrawingPalette) {
        context.fill(band(Frame.top, max(bottom - Frame.top, 0)), with: .color(palette.fabric))
    }

    private static func bottomBar(
        in context: inout GraphicsContext,
        bottom: CGFloat,
        height: CGFloat,
        palette: HACoverDrawingPalette
    ) {
        context.fill(band(bottom - height, height), with: .color(palette.fabricEdge))
    }

    /// The box a cover rolls into, casting a little shadow on it.
    private static func headrail(in context: inout GraphicsContext, height: CGFloat, palette: HACoverDrawingPalette) {
        var shadowed = context
        shadowed.addFilter(.shadow(color: .black.opacity(0.18), radius: 1.2, x: 0, y: 1.2))
        shadowed.fill(band(Frame.top, height), with: .color(palette.fabric))
    }

    /// One slat of a blind, with a darker lower face and a lighter upper edge once it is thick
    /// enough to show them.
    private static func slat(
        in context: inout GraphicsContext,
        top: CGFloat,
        thickness: CGFloat,
        palette: HACoverDrawingPalette
    ) {
        let face = max(0.4, thickness * 0.114)
        context.fill(band(top, max(1, thickness)), with: .color(palette.fabric))
        if thickness > 2.2 {
            context.fill(band(top + thickness - face, face), with: .color(palette.seam))
            context.fill(band(top, face * 0.55), with: .color(palette.lift.opacity(0.75)))
        }
    }

    // MARK: - Each shape's own

    private static func shutterSlats(
        in context: inout GraphicsContext,
        bottom: CGFloat,
        position: Double,
        palette: HACoverDrawingPalette
    ) {
        let slatHeight: CGFloat = 12
        var lineY = bottom - 4 - slatHeight
        while lineY > Frame.top {
            var line = Path()
            line.move(to: CGPoint(x: Frame.left, y: lineY))
            line.addLine(to: CGPoint(x: Frame.right, y: lineY))
            context.stroke(line, with: .color(palette.fabricEdge), lineWidth: 1)
            // The slots between slats show daylight as soon as the shutter is not shut.
            if position > 0 {
                var slotX = Frame.left + 8
                while slotX < Frame.right - 8 {
                    let slot = Path(
                        roundedRect: CGRect(x: slotX, y: lineY - 1.2, width: 7, height: 2.4),
                        cornerRadius: 1.2
                    )
                    context.fill(slot, with: .color(palette.slot))
                    slotX += 16
                }
            }
            lineY -= slatHeight
        }
    }

    private static func garagePanels(
        in context: inout GraphicsContext,
        bottom: CGFloat,
        palette: HACoverDrawingPalette
    ) {
        let panels = 5
        let panelHeight = Frame.height / CGFloat(panels)
        let firstPanelTop = bottom - Frame.height
        let lintel = Frame.top + 10.4
        for index in 0 ..< panels {
            let top = firstPanelTop + CGFloat(index) * panelHeight
            let panelBottom = top + panelHeight
            guard panelBottom > lintel else {
                continue
            }
            if top < lintel {
                // The panel turning the corner into the ceiling is in shadow.
                let opacity = 0.22 * Double((lintel - top) / panelHeight)
                context.fill(band(lintel, panelBottom - lintel), with: .color(.black.opacity(opacity)))
            } else {
                context.fill(band(top - 0.8, 1.6), with: .color(palette.seam))
            }
        }
    }

    private static func venetian(
        in context: inout GraphicsContext,
        position: Double,
        tiltOpenness: Double,
        palette: HACoverDrawingPalette
    ) {
        let pitch: CGFloat = 10
        let stackPitch: CGFloat = 0.6
        let flat: CGFloat = 0.8
        let thickness = 9 - 7 * CGFloat(min(max(tiltOpenness, 0), 100)) / 100
        let count = Int((Frame.height / pitch).rounded(.up)) + 1
        let first = Frame.top + thickness / 2
        let spacing = (Frame.top + Frame.height - thickness / 2 - first) / CGFloat(count - 1)
        let rail = coverBottom.coordinate(at: position)
        // Slats hang at their spacing until the bottom rail lifts them into a stack.
        let centers = (0 ..< count).map { index -> CGFloat in
            max(
                first + CGFloat(index) * stackPitch,
                min(first + CGFloat(index) * spacing, rail - thickness / 2 - CGFloat(count - 1 - index) * stackPitch)
            )
        }
        var openness = (0 ..< count - 1).map { index -> CGFloat in
            let gap = centers[index + 1] - centers[index] - stackPitch
            return min(max(gap / (spacing - stackPitch), 0), 1)
        }
        openness.append(openness.last ?? 1)
        for (center, open) in zip(centers, openness) {
            let height = flat + (thickness - flat) * open
            slat(in: &context, top: center - max(0.5, height / 2), thickness: height, palette: palette)
        }
        let last = centers.last ?? Frame.top
        for fraction in [0.22, 0.78] {
            let cord = Path(CGRect(
                x: Frame.left + Frame.width * fraction - 0.7,
                y: Frame.top,
                width: 1.4,
                height: last + 1 - Frame.top
            ))
            context.fill(cord, with: .color(palette.seam.opacity(0.85)))
        }
    }

    private static func awning(in context: inout GraphicsContext, position: Double, palette: HACoverDrawingPalette) {
        let bottom = awningHemY(position)
        var outline = Path()
        outline.move(to: CGPoint(x: Frame.left, y: Frame.top))
        outline.addLine(to: CGPoint(x: Frame.right, y: Frame.top))
        outline.addLine(to: CGPoint(x: Frame.right, y: bottom))
        addAwningScallops(to: &outline, bottom: bottom)
        outline.closeSubpath()
        context.fill(outline, with: .color(palette.fabric))
        let scallopWidth = Frame.width / CGFloat(awningScallops)
        for index in 1 ..< awningScallops {
            let seam = Path(CGRect(
                x: Frame.left + CGFloat(index) * scallopWidth - 0.3,
                y: Frame.top,
                width: 0.6,
                height: bottom - Frame.top
            ))
            context.fill(seam, with: .color(palette.seam.opacity(0.5)))
        }
    }

    /// A curtain at rest: its free edge and its folds hang with a slight sway that grows as it
    /// gathers. The frontend also swings it while it moves, which a still drawing has no use for.
    private static func curtain(in context: inout GraphicsContext, position: Double, palette: HACoverDrawingPalette) {
        let rows = 12
        let folds = 12
        let open = CGFloat(position) / 100
        let width = curtainFreeEdge.coordinate(at: position) - Frame.left
        let rest = open * 1.4
        func hang(_ t: CGFloat) -> CGFloat {
            pow(t, 1.3)
        }
        func restWave(_ t: CGFloat, delay: CGFloat = 0) -> CGFloat {
            sin(t * .pi * 2 - delay) * hang(t)
        }
        func line(_ x: (CGFloat) -> CGFloat) -> [CGPoint] {
            (0 ... rows).map { row in
                let t = CGFloat(row) / CGFloat(rows)
                return CGPoint(x: x(t), y: Frame.top + Frame.height * t)
            }
        }
        func polygon(_ points: [CGPoint]) -> Path {
            var path = Path()
            path.addLines(points)
            path.closeSubpath()
            return path
        }
        let hem = line { t in Frame.left + width + rest * restWave(t) }
        context.fill(
            polygon([CGPoint(x: Frame.left, y: Frame.top)] + hem + [CGPoint(x: Frame.left, y: Frame.bottom)]),
            with: .color(palette.fabric)
        )
        let foldLines = (1 ... folds).map { index -> [CGPoint] in
            let distance = 1 - CGFloat(index) / CGFloat(folds + 1)
            let weight = pow(1 - distance, 1.3)
            return line { t in
                Frame.left + width * CGFloat(index) / CGFloat(folds + 1)
                    + rest * 1.6 * restWave(t, delay: distance * 2.5) * open * (0.4 + 0.6 * weight)
            }
        }
        for index in stride(from: 0, to: foldLines.count - 1, by: 2) {
            context.fill(polygon(foldLines[index] + foldLines[index + 1].reversed()), with: .color(palette.stripe))
        }
    }

    private static func gate(in context: inout GraphicsContext, position: Double, palette: HACoverDrawingPalette) {
        let boards = 6
        let boardGap: CGFloat = 4
        let postWidth: CGFloat = 7
        let gateHeight = gateGround - gateTop
        let boardHeight = (gateHeight - boardGap * CGFloat(boards - 1)) / CGFloat(boards)
        let left = gateLeadingEdge.coordinate(at: position) - Frame.width
        for index in 0 ..< boards {
            let board = Path(
                roundedRect: CGRect(
                    x: left,
                    y: gateTop + CGFloat(index) * (boardHeight + boardGap),
                    width: Frame.width,
                    height: boardHeight
                ),
                cornerRadius: 2
            )
            context.fill(board, with: .color(palette.metal))
        }
        for x in [left, left + Frame.width - postWidth] {
            let post = Path(
                roundedRect: CGRect(x: x, y: gateTop, width: postWidth, height: gateHeight),
                cornerRadius: 2
            )
            context.fill(post, with: .color(palette.metal))
        }
    }

    private static func grass(in context: inout GraphicsContext, palette: HACoverDrawingPalette) {
        var path = Path()
        path.move(to: CGPoint(x: Frame.left, y: Frame.bottom))
        path.addLine(to: CGPoint(x: Frame.left, y: gateGround))
        var x = Frame.left
        var index = 0
        while x < Frame.right {
            path.addQuadCurve(
                to: CGPoint(x: x + 9, y: gateGround),
                control: CGPoint(x: x + 4.5, y: gateGround - (index % 3 == 1 ? 6 : 4))
            )
            x += 9
            index += 1
        }
        path.addLine(to: CGPoint(x: x, y: Frame.bottom))
        path.closeSubpath()
        context.fill(
            path,
            with: .linearGradient(
                Gradient(colors: [palette.grassTop, palette.grassBottom]),
                startPoint: CGPoint(x: Frame.centerX, y: gateGround - 6),
                endPoint: CGPoint(x: Frame.centerX, y: Frame.bottom)
            )
        )
    }
}
#endif
