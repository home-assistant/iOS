import HADashboardUIKit

/// A page the profile's first page leads to.
enum DashboardProfileSubpage: String, CaseIterable, Identifiable {
    /// The default dashboard and the sidebar (`ha-profile-section-preferences`, whose theme the
    /// first page has).
    case appearance
    /// The language, and how dates, times and numbers are written
    /// (`ha-profile-section-localization`).
    case localization
    /// The password, multi-factor authentication, sessions and tokens
    /// (`ha-profile-section-security`).
    case security

    /// The page an address opens above the first one; `nil` when it opens the first page.
    init?(address: String?) {
        switch address.flatMap(ProfileSection.init(address:)) {
        case .preferences: self = .appearance
        case .localization: self = .localization
        case .security: self = .security
        case .dashboard, .browser, .unknown, nil: return nil
        }
    }

    var id: String {
        rawValue
    }

    var icon: MaterialDesignIcons {
        switch self {
        case .appearance: .tuneIcon
        case .localization: .earthIcon
        case .security: .lockIcon
        }
    }

    func title(_ strings: DashboardPanelStrings) -> String {
        switch self {
        case .appearance: strings.profileUserPreferences
        case .localization: strings.profileLocalization
        case .security: strings.profileSecurity
        }
    }

    func description(_ strings: DashboardPanelStrings) -> String {
        switch self {
        case .appearance: strings.profileUserPreferencesDescription
        case .localization: strings.profileLocalizationDescription
        case .security: strings.profileSecurityDescription
        }
    }
}
