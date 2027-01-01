import SwiftUI

/// The namespaces the pages of a pager have their cards in as sources of transitions, one each: the
/// cards of two views can go by the same name.
///
/// Which page is on screen is only looked up when something grows out of a card. Told to the pages
/// themselves, it would have everything on them checked again on every swipe.
@MainActor
final class NativeDashboardPageSources {
    /// By the `id` of the page's view.
    var namespaces: [String: Namespace.ID] = [:]
    /// The `id` of the view on screen.
    var shown: String

    init(shown: String) {
        self.shown = shown
    }

    /// What the cards on screen are transition sources in.
    var current: Namespace.ID? {
        namespaces[shown]
    }
}
