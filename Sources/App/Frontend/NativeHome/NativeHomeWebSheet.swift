import Shared
import SwiftUI

/// The sheet a web-only page opens in from a native dashboard, growing out of what was tapped.
///
/// The page fills the sheet edge to edge, under the bar and to the bottom of the screen: the
/// frontend lays itself out around the insets it is told about, so its own header starts below the
/// close button and its colours reach the edges.
struct NativeHomeWebSheet: View {
    @Environment(\.dismiss) private var dismiss

    let server: Server
    let page: NativeHomeWebPage
    /// The namespace the dashboard's cards and badges are transition sources in.
    let transitionNamespace: Namespace.ID
    /// Called with each address the page moves to.
    let onNavigate: (String) -> Void

    var body: some View {
        NavigationStack {
            NativeHomeWebPageView(server: server, path: page.path, onNavigate: onNavigate)
                .ignoresSafeArea()
                .navigationBarTitleDisplayMode(.inline)
                .toolbarBackground(.hidden, for: .navigationBar)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        CloseButton(alternativeAction: { dismiss() })
                            // A bar button is the colour of the bar's other glyphs, not the accent's.
                            .tint(.primary)
                    }
                }
        }
        .modify { view in
            if #available(iOS 18.0, *), let sourceID = page.sourceID {
                view.navigationTransition(.zoom(sourceID: sourceID, in: transitionNamespace))
            } else {
                view
            }
        }
    }
}

#Preview {
    NativeHomeWebSheet(
        server: ServerFixture.standard,
        page: NativeHomeWebPage(path: "/config/repairs", sourceID: nil),
        transitionNamespace: Namespace().wrappedValue,
        onNavigate: { _ in }
    )
}
