#if os(watchOS)
/// The theme variables the renderer draws a dashboard's surfaces and text with, by the names the
/// frontend gives them.
enum ThemeVariable: String, CaseIterable {
    case background = "primary-background-color"
    case card = "card-background-color"
    case primaryText = "primary-text-color"
    case secondaryText = "secondary-text-color"
    case primary = "primary-color"
    case icon = "state-icon-color"
    case error = "error-color"
    case warning = "warning-color"
}
#endif
