import Shared
import SwiftUI

/// Marks a card or a badge as something a presentation can grow out of, and tells the dashboard
/// when it is the one that was tapped.
///
/// What a tap does is decided far from the view that took it (the tap becomes a request the host
/// carries out), so the view cannot hand itself to the presentation. It leaves its name instead,
/// for the host to find when the request turns out to present something.
struct DashboardTapSource: ViewModifier {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.dashboardTransitionNamespace) private var namespace

    let id: String

    func body(content: Content) -> some View {
        content
            .modify { view in
                if #available(iOS 18.0, *), let namespace {
                    view.matchedTransitionSource(id: id, in: namespace)
                } else {
                    view
                }
            }
            // Alongside whatever the card does with the tap, never instead of it.
            .simultaneousGesture(TapGesture().onEnded {
                context.lastTapSource = id
            })
    }
}

extension View {
    /// Makes this card or badge a source a presentation can grow out of. `id` is unique in its view.
    func dashboardTapSource(id: String) -> some View {
        modifier(DashboardTapSource(id: id))
    }
}

#Preview {
    DashboardCardView(card: DashboardPreviewFixtures.card(yaml: "type: tile\nentity: light.ceiling"))
        .dashboardTapSource(id: "preview")
        .padding()
        .environmentObject(DashboardPreviewFixtures.context)
}
