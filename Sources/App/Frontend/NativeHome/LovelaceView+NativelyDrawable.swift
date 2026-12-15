import Shared

extension LovelaceView {
    /// Whether the native renderer can stand in for the frontend on this view: it has cards, and
    /// each of them has a native version.
    ///
    /// The built-in home dashboard is made of cards that all do. A dashboard of the user's can hold
    /// anything, custom cards included, and a view with one card missing is better left to the
    /// frontend than shown with a hole in it.
    var isNativelyDrawable: Bool {
        strategy == nil && !allCards.isEmpty && unsupportedCardTypes.isEmpty
    }
}
