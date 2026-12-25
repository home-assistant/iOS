import Shared
import SwiftUI

/// The strip behind the status bar while the web frontend stays below it, in the frontend's colour.
/// Draws nothing while the frontend runs to the top edge.
struct ThemedStatusBarView: View {
    /// What the web view publishes for the strip; `nil` when it draws behind the status bar itself.
    let color: UIColor?

    var body: some View {
        GeometryReader { proxy in
            if let color {
                Color(uiColor: color)
                    .frame(height: proxy.safeAreaInsets.top)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                    .ignoresSafeArea(edges: .top)
            }
        }
        .allowsHitTesting(false)
    }
}

#Preview {
    ThemedStatusBarView(color: .systemTeal)
}
