import Foundation
import SwiftUI

public struct RoundedCorner: Shape {
    public var radius: CGFloat = .infinity
    public var corners: UIRectCorner = .allCorners

    public init(radius: CGFloat = .infinity, corners: UIRectCorner = .allCorners) {
        self.radius = radius
        self.corners = corners
    }

    public func path(in rect: CGRect) -> Path {
        #if os(macOS)
        let limitedRadius = min(radius, min(rect.width, rect.height) / 2)
        return Path(
            roundedRect: rect,
            cornerRadii: RectangleCornerRadii(
                topLeading: corners.contains(.topLeft) ? limitedRadius : 0,
                bottomLeading: corners.contains(.bottomLeft) ? limitedRadius : 0,
                bottomTrailing: corners.contains(.bottomRight) ? limitedRadius : 0,
                topTrailing: corners.contains(.topRight) ? limitedRadius : 0
            )
        )
        #else
        let path = UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        )
        return Path(path.cgPath)
        #endif
    }
}

public extension View {
    func roundedCorner(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape(RoundedCorner(radius: radius, corners: corners))
    }
}
