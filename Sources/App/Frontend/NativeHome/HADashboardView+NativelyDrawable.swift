import Shared

extension HADashboardView {
    /// Whether the native renderer draws this view: every view that is written out card by card.
    ///
    /// A card with no native version is drawn as a placeholder that names it. The one view not
    /// drawn is a view the frontend generates itself, from a strategy the app has no port of.
    var isNativelyDrawable: Bool {
        strategy == nil
    }
}
