#if os(tvOS)
/// The theme as it is drawn on a television.
extension ResolvedTheme {
    /// This theme, with a page a little darker than the frontend's when it is the frontend's own light one.
    ///
    /// The frontend's white cards on a page that is nearly white are told apart by a thin line, which is lost
    /// from across the room. A theme that sets the colour of its page or of its cards chose how they
    /// go together, and keeps them.
    var onTelevision: ResolvedTheme {
        let chosen = [ThemeVariable.background, .card].contains { rules[$0.rawValue] != nil }
        guard !isDark, !chosen else {
            return self
        }
        return ResolvedTheme(
            name: name,
            isDark: isDark,
            rules: rules.merging([ThemeVariable.background.rawValue: Self.lightPage]) { own, _ in own }
        )
    }

    private static let lightPage = "#f2f2f2"
}
#endif
