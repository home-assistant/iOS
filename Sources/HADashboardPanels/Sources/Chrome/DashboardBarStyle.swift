import SwiftUI

/// How the native home's screens show their title: large, at the leading edge of the bar, with the
/// bar's buttons (the user's picture, then the menu) at its trailing edge. The content goes on
/// under the bar, which is no more than a soft blur at its edge, or a solid bar where the screen
/// asks for one.
public struct DashboardBarStyle: ViewModifier {
    /// Whether the top bar is solid, with a hard edge, rather than a soft blur.
    public var isSolid = false

    public func body(content: Content) -> some View {
        if #available(iOS 26.0, *) {
            content
                .toolbarTitleDisplayMode(.inlineLarge)
                .scrollEdgeEffectStyle(isSolid ? .hard : .soft, for: .top)
                .scrollEdgeEffectStyle(.soft, for: .bottom)
        } else if #available(iOS 17.0, *) {
            content.toolbarTitleDisplayMode(.inlineLarge)
        } else {
            content.navigationBarTitleDisplayMode(.inline)
        }
    }
}

public extension View {
    /// Gives a screen of the native home its bar: see ``DashboardBarStyle``.
    ///
    /// - Parameter isSolid: a solid top bar instead of a soft blur.
    func dashboardBarStyle(isSolid: Bool = false) -> some View {
        modifier(DashboardBarStyle(isSolid: isSolid))
    }
}

#Preview {
    NavigationStack {
        ScrollView {
            Color.blue.frame(height: 2000)
        }
        .navigationTitle("Overview")
        .dashboardBarStyle()
    }
}
