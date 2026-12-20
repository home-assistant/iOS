import SwiftUI

/// A view that comes in or goes out by its height: it grows from nothing to its own height as it
/// appears, and shrinks to nothing as it goes, fading as it does. In a dashboard's grid the row
/// grows with it, so the cards around it slide aside rather than a card popping in on top of them.
///
/// Its height is only held while it moves; once in, the view is laid out as it would be without it.
struct HAGrowTransition: ViewModifier, Animatable {
    /// How far in the view is: 0 out of sight, 1 in.
    var progress: CGFloat
    @State private var height: CGFloat?

    var animatableData: CGFloat {
        get { progress }
        set { progress = newValue }
    }

    func body(content: Content) -> some View {
        if progress >= 1 {
            content
        } else {
            content
                .fixedSize(horizontal: false, vertical: true)
                .onGeometryChange(for: CGFloat.self, of: \.size.height) { height = $0 }
                .frame(height: (height ?? .zero) * progress, alignment: .top)
                .clipped()
                .opacity(progress)
        }
    }
}

public extension AnyTransition {
    /// Comes in by growing to its height and goes out by shrinking from it: ``HAGrowTransition``.
    static var haGrow: AnyTransition {
        .modifier(active: HAGrowTransition(progress: .zero), identity: HAGrowTransition(progress: 1))
    }
}
