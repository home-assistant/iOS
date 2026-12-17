#if !os(watchOS)
import SwiftUI

/// A drawing of a cover that is also its control: drag its edge to where it should go. The
/// SwiftUI counterpart of the frontend's `ha-state-control-cover`.
///
/// A cover that can be set to a position follows the finger and is sent there on release; a tap
/// sends it to where it was tapped. A cover that only opens and closes resists the finger, and
/// opens or closes when let go past half of the way.
///
/// The frontend eases the drawing between values with springs. This one draws each value as it
/// is: what it shows at rest is the same.
public struct HAStateControlCover: View {
    /// Which of the cover's buttons a swipe stands for.
    public typealias SwipeAction = HACoverDrag.Action

    private let shape: HACoverShape
    private let value: Double?
    private let position: Double
    private let tiltOpenness: Double
    private let drawsPosition: Bool
    private let requestedValue: Double?
    private let canSetValue: Bool
    private let swipeActions: Set<SwipeAction>
    private let movement: SwipeAction?
    private let isDisabled: Bool
    private let label: String?
    private let valueText: (Double) -> String
    private let onSetValue: (Double) -> Void
    private let onSwipe: (SwipeAction) -> Void
    private let onDragChanged: (HACoverDrag?) -> Void

    @State private var drag: HACoverDrag?
    @State private var dragStart: DragStart?
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.layoutDirection) private var layoutDirection

    /// What a drag started from.
    private struct DragStart {
        let pointer: Double
        let value: Double
        let action: SwipeAction?
    }

    /// `clamp(200px, 45vh, 300px)`: as large as it gets on a phone held upright.
    private static let side: CGFloat = 300
    /// How far a finger moves before it is dragging rather than tapping.
    private static let dragThreshold: CGFloat = 6
    private static let swipeResistance = 20.0
    private static let knobRadius: CGFloat = 12
    private static let gaugeWidth: CGFloat = 16

    /// - Parameters:
    ///   - shape: What kind of cover is drawn.
    ///   - value: Where the cover is in what is being controlled (its position, or its tilt),
    ///     from 0 to 100. `nil` when the cover does not say.
    ///   - position: Where the cover is along its travel, for the drawing, whatever is controlled.
    ///   - tiltOpenness: How open its slats are, from 0 to 100.
    ///   - drawsPosition: `false` for a cover that does not say where it is: it is drawn open.
    ///   - requestedValue: Where the cover was asked to go and has not reached yet: the handle
    ///     waits there, with a line across the drawing.
    ///   - canSetValue: Whether the cover can be sent to a value. Otherwise it only opens and
    ///     closes, by a swipe.
    ///   - swipeActions: What a swipe can do to a cover that only opens and closes.
    ///   - movement: Which way the cover is moving right now, shown as chevrons on it.
    ///   - label: What is being controlled, for assistive technologies.
    ///   - valueText: A value in words, for assistive technologies.
    ///   - onSetValue: Called with the value the cover is let go at, or tapped at.
    ///   - onSwipe: Called when a swipe is let go past half of the way.
    ///   - onDragChanged: Called as a drag starts, moves and ends, for whoever shows its value.
    public init(
        shape: HACoverShape,
        value: Double?,
        position: Double,
        tiltOpenness: Double = 0,
        drawsPosition: Bool = true,
        requestedValue: Double? = nil,
        canSetValue: Bool = true,
        swipeActions: Set<SwipeAction> = [],
        movement: SwipeAction? = nil,
        isDisabled: Bool = false,
        label: String? = nil,
        valueText: @escaping (Double) -> String = { "\(Int($0.rounded()))" },
        onSetValue: @escaping (Double) -> Void = { _ in },
        onSwipe: @escaping (SwipeAction) -> Void = { _ in },
        onDragChanged: @escaping (HACoverDrag?) -> Void = { _ in }
    ) {
        self.shape = shape
        self.value = value
        self.position = position
        self.tiltOpenness = tiltOpenness
        self.drawsPosition = drawsPosition
        self.requestedValue = requestedValue
        self.canSetValue = canSetValue
        self.swipeActions = swipeActions
        self.movement = movement
        self.isDisabled = isDisabled
        self.label = label
        self.valueText = valueText
        self.onSetValue = onSetValue
        self.onSwipe = onSwipe
        self.onDragChanged = onDragChanged
    }

    private var isOpenCloseOnly: Bool {
        !canSetValue && !swipeActions.isEmpty
    }

    private var isInteractive: Bool {
        !isDisabled && (canSetValue || (isOpenCloseOnly && value != nil))
    }

    private var isChanging: Bool {
        drag != nil || requestedValue != nil
    }

    /// Where the handle rests: where the cover was asked to go, else where it is.
    private var handleGoal: Double {
        requestedValue ?? (value ?? 0).rounded()
    }

    private var handleValue: Double {
        drag?.value ?? handleGoal
    }

    private var isFlipped: Bool {
        shape.isHorizontal && layoutDirection == .rightToLeft
    }

    public var body: some View {
        Canvas { context, size in
            let scale = size.width / HACoverShape.viewBox
            context.scaleBy(x: scale, y: scale)
            draw(in: &context)
        }
        .frame(width: Self.side, height: Self.side)
        .contentShape(RoundedRectangle(cornerRadius: Self.side * 22 / HACoverShape.viewBox))
        .gesture(dragGesture, including: isInteractive ? .all : .none)
        .opacity(isDisabled ? 0.4 : 1)
        .accessibilityElement()
        .accessibilityLabel(optional: label)
        .accessibilityValue(Text(valueText(handleValue)))
        .accessibilityAdjustableAction { direction in
            guard isInteractive, canSetValue else { return }
            switch direction {
            case .increment: onSetValue(min(handleGoal + 10, 100))
            case .decrement: onSetValue(max(handleGoal - 10, 0))
            @unknown default: break
            }
        }
    }

    // MARK: - Drawing

    private func draw(in context: inout GraphicsContext) {
        let palette = colorScheme == .dark ? HACoverDrawingPalette.dark : .light
        let viewBox = HACoverShape.viewBox
        let frame = HACoverShape.Frame.rect
        // The frame is the dialog's surface with a fifth of the disabled grey over it: two coats,
        // so that the opening's edge below covers what was drawn up to it.
        let frameCoats = [Color.haCardBackground, Color.haDisabled.opacity(0.2)]
        for coat in frameCoats {
            context.fill(
                Path(roundedRect: CGRect(x: 0, y: 0, width: viewBox, height: viewBox), cornerRadius: 22),
                with: .color(coat)
            )
        }
        if isFlipped {
            context.translateBy(x: viewBox, y: 0)
            context.scaleBy(x: -1, y: 1)
        }
        // While the cover's own position is dragged, it is drawn where the finger has it.
        let drawnPosition = (drag != nil && !shape.hasGauge) ? handleValue : position
        var opening = context
        opening.clip(to: Path(roundedRect: frame, cornerRadius: 12))
        drawSky(in: &opening, palette: palette)
        shape.draw(
            in: &opening,
            position: drawnPosition,
            tiltOpenness: tiltOpenness,
            drawsCover: drawsPosition || drag != nil,
            palette: palette
        )
        let showsTarget = isChanging && (value == nil || abs(handleValue - (value ?? 0)) > 1)
        if showsTarget, let line = shape.targetLine(at: handleValue) {
            var shadowed = opening
            shadowed.addFilter(.shadow(color: palette.handleShadow, radius: 1.5, x: 0, y: 1))
            shadowed.stroke(line, with: .color(palette.handle), style: StrokeStyle(lineWidth: 2, lineCap: .round))
        }
        // The opening's edge, in the frame's colour over whatever was drawn up to it.
        for coat in frameCoats {
            context.stroke(
                Path(roundedRect: frame.insetBy(dx: -0.5, dy: -0.5), cornerRadius: 12.5),
                with: .color(coat),
                lineWidth: 3
            )
        }
        if let movement, !shape.hasGauge, value != nil {
            drawMovingHint(in: &context, movement: movement, palette: palette)
        }
        if isInteractive, value != nil || isChanging {
            drawHandle(in: &context, palette: palette)
        }
    }

    /// The view through the opening: a sky lit from the top left.
    private func drawSky(in context: inout GraphicsContext, palette: HACoverDrawingPalette) {
        let frame = HACoverShape.Frame.rect
        let rect = Path(frame)
        context.fill(rect, with: .linearGradient(
            Gradient(colors: [palette.skyTop, palette.skyBottom]),
            startPoint: CGPoint(x: frame.midX, y: frame.minY),
            endPoint: CGPoint(x: frame.midX, y: frame.maxY)
        ))
        context.fill(rect, with: .radialGradient(
            Gradient(colors: [palette.skyWarm.opacity(0.55), palette.skyWarm.opacity(0)]),
            center: CGPoint(x: frame.minX + frame.width * 0.22, y: frame.minY + frame.height * 0.14),
            startRadius: 0,
            endRadius: frame.width * 0.58
        ))
        context.fill(rect, with: .radialGradient(
            Gradient(colors: [palette.skyCool.opacity(0.45), palette.skyCool.opacity(0)]),
            center: CGPoint(x: frame.minX + frame.width * 0.82, y: frame.minY + frame.height * 0.92),
            startRadius: 0,
            endRadius: frame.width * 0.62
        ))
    }

    private func drawHandle(in context: inout GraphicsContext, palette: HACoverDrawingPalette) {
        let point = shape.handlePoint(at: handleValue)
        var shadowed = context
        if shape.hasGauge {
            let railTop = shape.handlePoint(at: 100).y
            let railBottom = shape.handlePoint(at: 0).y
            let rail = CGRect(
                x: point.x - Self.gaugeWidth / 2,
                y: railTop - Self.gaugeWidth / 2,
                width: Self.gaugeWidth,
                height: railBottom - railTop + Self.gaugeWidth
            )
            context.fill(Path(roundedRect: rail, cornerRadius: Self.gaugeWidth / 2), with: .color(palette.gauge))
            shadowed.addFilter(.shadow(color: palette.handleShadow, radius: 1.5, x: 0, y: 0.5))
            let radius = Self.gaugeWidth / 2 - 2
            shadowed.fill(
                Path(ellipseIn: CGRect(
                    x: point.x - radius,
                    y: point.y - radius,
                    width: radius * 2,
                    height: radius * 2
                )),
                with: .color(palette.handle)
            )
            return
        }
        shadowed.addFilter(.shadow(color: palette.handleShadow, radius: 2, x: 0, y: 1))
        shadowed.fill(
            Path(ellipseIn: CGRect(
                x: point.x - Self.knobRadius,
                y: point.y - Self.knobRadius,
                width: Self.knobRadius * 2,
                height: Self.knobRadius * 2
            )),
            with: .color(palette.handle)
        )
        // Two chevrons that point the two ways the knob goes.
        var chevrons = Path()
        chevrons.move(to: CGPoint(x: -2.5, y: -3.5))
        chevrons.addLine(to: CGPoint(x: -6, y: 0))
        chevrons.addLine(to: CGPoint(x: -2.5, y: 3.5))
        chevrons.move(to: CGPoint(x: 2.5, y: -3.5))
        chevrons.addLine(to: CGPoint(x: 6, y: 0))
        chevrons.addLine(to: CGPoint(x: 2.5, y: 3.5))
        var knob = context
        knob.translateBy(x: point.x, y: point.y)
        knob.rotate(by: .degrees(shape.isHorizontal ? 0 : 90))
        knob.stroke(
            chevrons,
            with: .color(palette.handleIcon),
            style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round)
        )
    }

    /// Two chevrons on the cover that point the way it is moving.
    private func drawMovingHint(
        in context: inout GraphicsContext,
        movement: SwipeAction,
        palette: HACoverDrawingPalette
    ) {
        let anchor = requestedValue ?? value ?? 0
        let point = shape.handlePoint(at: anchor >= 50 ? anchor / 2 : (anchor + 100) / 2)
        let openingAngle: Double = switch shape.opening {
        case .up: 0
        case .down: 180
        case .left: -90
        }
        var hint = context
        hint.translateBy(x: point.x, y: point.y)
        hint.rotate(by: .degrees(movement == .open ? openingAngle : openingAngle + 180))
        hint.addFilter(.shadow(color: palette.handleShadow, radius: 1.5, x: 0, y: 1))
        let style = StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round)
        var back = Path()
        back.move(to: CGPoint(x: -6, y: 6.5))
        back.addLine(to: CGPoint(x: 0, y: 0.5))
        back.addLine(to: CGPoint(x: 6, y: 6.5))
        hint.stroke(back, with: .color(palette.handle.opacity(0.45)), style: style)
        var front = Path()
        front.move(to: CGPoint(x: -6, y: -0.5))
        front.addLine(to: CGPoint(x: 0, y: -6.5))
        front.addLine(to: CGPoint(x: 6, y: -0.5))
        hint.stroke(front, with: .color(palette.handle.opacity(0.8)), style: style)
    }

    // MARK: - Dragging

    /// The value under a point of the view.
    private func pointerValue(at location: CGPoint) -> Double {
        var point = CGPoint(
            x: location.x / Self.side * HACoverShape.viewBox,
            y: location.y / Self.side * HACoverShape.viewBox
        )
        if isFlipped {
            point.x = HACoverShape.viewBox - point.x
        }
        return shape.value(at: point)
    }

    private static func clamped(_ value: Double) -> Double {
        min(max(value, 0), 100)
    }

    /// How far a swipe has gone for how far the finger has: it gives way less and less.
    private static func resisted(_ distance: Double) -> Double {
        swipeResistance * (1 - exp(-max(0, distance) / 30))
    }

    private var dragGesture: some Gesture {
        DragGesture(minimumDistance: 0)
            .onChanged { gesture in
                let start = dragStart ?? beginDrag(at: gesture.startLocation)
                dragStart = start
                let distance = hypot(gesture.translation.width, gesture.translation.height)
                guard drag != nil || distance >= Self.dragThreshold else {
                    return
                }
                let pointer = pointerValue(at: gesture.location)
                if canSetValue {
                    let dragged = Self.clamped((start.value + pointer - start.pointer).rounded())
                    update(HACoverDrag(value: dragged, swipe: nil))
                } else if let action = start.action {
                    let isClosing = action == .close
                    let progress = (pointer - start.pointer) * (isClosing ? -1 : 1)
                    let passedHalfway = progress > 50
                    let travel = passedHalfway ? 100 - Self.resisted(100 - progress) : Self.resisted(progress)
                    update(HACoverDrag(
                        value: isClosing ? 100 - travel : travel,
                        swipe: HACoverDrag.Swipe(action: action, passedHalfway: passedHalfway)
                    ))
                }
            }
            .onEnded { gesture in
                let start = dragStart
                let ended = drag
                dragStart = nil
                update(nil)
                guard let start else {
                    return
                }
                let pointer = pointerValue(at: gesture.location)
                if canSetValue {
                    // Let go of a drag where it is; a tap sends the cover to where it was tapped.
                    if ended == nil {
                        HADesignSystemEnvironment.current.playHaptic(.tap)
                    }
                    onSetValue(ended?.value ?? Self.clamped(pointer.rounded()))
                } else if let action = start.action {
                    let isClosing = action == .close
                    if let ended {
                        if ended.swipe?.passedHalfway == true {
                            onSwipe(action)
                        }
                    } else if (pointer >= 50) != isClosing {
                        // A tap on the half the cover would move into.
                        HADesignSystemEnvironment.current.playHaptic(.tap)
                        onSwipe(action)
                    }
                }
            }
    }

    private func beginDrag(at location: CGPoint) -> DragStart {
        let pointer = pointerValue(at: location)
        if canSetValue {
            // A cover that does not say where it is starts from under the finger.
            let start = (value == nil && requestedValue == nil) ? pointer : handleGoal
            return DragStart(pointer: pointer, value: start, action: nil)
        }
        let action: SwipeAction = handleGoal >= 50 ? .close : .open
        return DragStart(pointer: pointer, value: handleGoal, action: swipeActions.contains(action) ? action : nil)
    }

    private func update(_ newDrag: HACoverDrag?) {
        guard newDrag != drag else {
            return
        }
        // A dragged cover is felt as a slider is; a swipe is felt where it passes the half of
        // the way after which letting go carries it out.
        if let newDrag, let old = drag {
            if newDrag.swipe == nil {
                if let haptic = HASliderHaptics.haptic(from: old.value, to: newDrag.value, scale: HASliderScale()) {
                    HADesignSystemEnvironment.current.playHaptic(haptic)
                }
            } else if newDrag.swipe?.passedHalfway != old.swipe?.passedHalfway {
                HADesignSystemEnvironment.current.playHaptic(.step)
            }
        }
        drag = newDrag
        onDragChanged(newDrag)
    }
}

#Preview {
    ScrollView {
        VStack(spacing: DesignSystem.Spaces.three) {
            ForEach(HACoverShape.allCases, id: \.rawValue) { shape in
                HAStateControlCover(shape: shape, value: 60, position: 60, tiltOpenness: 50)
            }
        }
        .padding()
    }
}

extension HAStateControlCover: FrontendComponent {
    public static var frontendComponentName: String { "ha-state-control-cover" }
    public static var frontendComponentVersion: String { "2026-12-11" }
}
#endif
