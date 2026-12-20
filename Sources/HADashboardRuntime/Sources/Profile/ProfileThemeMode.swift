import Foundation

/// Whether the chosen theme is drawn light, dark, or as the device is: the theme settings' mode
/// (`dark` of the user's `theme` data, which is missing for `auto`).
public enum ProfileThemeMode: String, CaseIterable, Hashable, Sendable {
    case auto
    case light
    case dark

    /// The mode a saved `dark` field says.
    public init(dark: Bool?) {
        switch dark {
        case nil: self = .auto
        case false?: self = .light
        case true?: self = .dark
        }
    }

    /// The `dark` field the mode is saved as; `nil` leaves it out.
    public var dark: Bool? {
        switch self {
        case .auto: nil
        case .light: false
        case .dark: true
        }
    }
}
