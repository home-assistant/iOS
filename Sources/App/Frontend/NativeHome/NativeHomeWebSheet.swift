import Shared
import SwiftUI

/// The sheet a web-only page opens in from a native dashboard, growing out of what was tapped.
struct NativeHomeWebSheet: View {
    let server: Server
    let page: NativeHomeWebPage
    /// The namespace the dashboard's cards and badges are transition sources in.
    let transitionNamespace: Namespace.ID
    /// Called with each address the page moves to.
    let onNavigate: (String) -> Void
    let onClose: () -> Void

    var body: some View {
        NavigationStack {
            NativeHomeWebPageView(server: server, path: page.path, onNavigate: onNavigate)
                .ignoresSafeArea(edges: .bottom)
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        CloseButton(alternativeAction: onClose)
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
        onNavigate: { _ in },
        onClose: {}
    )
}
