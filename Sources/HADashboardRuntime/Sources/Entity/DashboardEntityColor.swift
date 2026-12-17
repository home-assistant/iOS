/// The colour a card gives an entity, in the terms a theme turns into a colour. A renderer reads
/// it top to bottom and stops at the first thing its theme has:
///
/// 1. ``configuredName``, when the theme knows the name: that colour while the entity is
///    active, ``fallback`` while it is not.
/// 2. ``lightRGB``, when it is a colour.
/// 3. The first of ``themeVariables`` the theme has.
/// 4. ``fallback``.
public struct DashboardEntityColor: Equatable, Sendable {
    /// A colour the card's configuration names: one of the frontend's colour names (`red`,
    /// `deep-orange`, `primary`, `accent`) or a CSS hex colour. `state` and `none` name none.
    public var configuredName: String?
    /// Whether the entity counts as active in the state it is in.
    public var isActive: Bool
    /// The colour a light shines in, as its `rgb_color` attribute has it: red, green and blue
    /// from 0 to 255.
    public var lightRGB: [Double]?
    /// The theme's variables for the entity in this state, the most specific first.
    public var themeVariables: [String]
    /// What it is drawn in when nothing above gives a colour.
    public var fallback: StateColorVariable

    public init(
        configuredName: String? = nil,
        isActive: Bool,
        lightRGB: [Double]? = nil,
        themeVariables: [String] = [],
        fallback: StateColorVariable
    ) {
        self.configuredName = configuredName
        self.isActive = isActive
        self.lightRGB = lightRGB
        self.themeVariables = themeVariables
        self.fallback = fallback
    }
}
