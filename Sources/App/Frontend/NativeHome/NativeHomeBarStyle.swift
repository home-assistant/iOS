import SwiftUI

/// How the native home's screens show their title: large, at the leading edge of the bar, with the
/// bar's buttons (the user's picture, then the menu) at its trailing edge. The content goes on
/// under the bar, which is no more than a soft blur at its edge.
struct NativeHomeBarStyle: ViewModifier {
    func body(content: Content) -> some View {
        if #available(iOS 26.0, *) {
            content
                .toolbarTitleDisplayMode(.inlineLarge)
                .scrollEdgeEffectStyle(.soft, for: [.top, .bottom])
        } else if #available(iOS 17.0, *) {
            content.toolbarTitleDisplayMode(.inlineLarge)
        } else {
            content.navigationBarTitleDisplayMode(.inline)
        }
    }
}

extension View {
    /// Gives a screen of the native home its bar: see ``NativeHomeBarStyle``.
    func nativeHomeBarStyle() -> some View {
        modifier(NativeHomeBarStyle())
    }
}

#Preview {
    NavigationStack {
        ScrollView {
            Color.blue.frame(height: 2000)
        }
        .navigationTitle("Overview")
        .nativeHomeBarStyle()
    }
}
