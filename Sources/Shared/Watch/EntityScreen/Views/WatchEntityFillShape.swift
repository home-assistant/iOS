import SwiftUI

/// The part of the screen an entity's colour covers: up from the bottom, down from the top like a
/// blind, or in from the sides like curtains.
public struct WatchEntityFillShape: Shape {
    var origin: WatchEntityFill.Origin
    /// 0...1.
    var level: Double

    public var animatableData: Double {
        get { level }
        set { level = newValue }
    }

    /// How much of a panel stays in view when it is fully open, so curtains never leave the screen.
    static let restingPanel = 0.1

    public func path(in rect: CGRect) -> Path {
        let level = CGFloat(min(max(level, 0), 1))
        var path = Path()
        switch origin {
        case .bottom:
            path.addRect(CGRect(
                x: rect.minX,
                y: rect.maxY - rect.height * level,
                width: rect.width,
                height: rect.height * level
            ))
        case .top:
            path.addRect(CGRect(x: rect.minX, y: rect.minY, width: rect.width, height: rect.height * level))
        case .sides:
            let width = rect.width / 2 * (Self.restingPanel + (1 - Self.restingPanel) * level)
            path.addRect(CGRect(x: rect.minX, y: rect.minY, width: width, height: rect.height))
            path.addRect(CGRect(x: rect.maxX - width, y: rect.minY, width: width, height: rect.height))
        case .side:
            let width = rect.width * (Self.restingPanel + (1 - Self.restingPanel) * level)
            path.addRect(CGRect(x: rect.minX, y: rect.minY, width: width, height: rect.height))
        }
        return path
    }

    /// The level of a panel that covers a share of its way: the reverse of the part that stays in
    /// view when it is open.
    private static func panelLevel(covered: CGFloat) -> CGFloat {
        (covered - CGFloat(restingPanel)) / CGFloat(1 - restingPanel)
    }

    /// The level a touch at a point asks for: how far the colour has to come to reach it.
    public static func level(at point: CGPoint, in size: CGSize, origin: WatchEntityFill.Origin) -> Double {
        guard size.width > 0, size.height > 0 else { return 0 }
        let raw: CGFloat
        switch origin {
        case .bottom: raw = 1 - point.y / size.height
        case .top: raw = point.y / size.height
        case .sides: raw = panelLevel(covered: 1 - abs(point.x - size.width / 2) / (size.width / 2))
        case .side: raw = panelLevel(covered: point.x / size.width)
        }
        return Double(min(max(raw, 0), 1))
    }
}

#Preview {
    WatchEntityFillShape(origin: .sides, level: 0.5)
        .fill(.purple)
        .frame(width: 208, height: 248)
        .background(.black)
}
