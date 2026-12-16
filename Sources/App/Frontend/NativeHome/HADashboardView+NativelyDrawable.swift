import Shared

extension HADashboardView {
    /// Whether the native renderer stands in for the frontend on this view: every view that is
    /// written out card by card.
    ///
    /// A card with no native version is drawn as a placeholder that names it, and the view's menu
    /// can show its web version. The one view left to the frontend is a view it generates itself,
    /// from a strategy the app has no port of.
    var isNativelyDrawable: Bool {
        strategy == nil
    }
}
