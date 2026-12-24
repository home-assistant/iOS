import Shared

/// What the bar's "Add to Home Assistant" adds, in the order the frontend lists it.
enum NativeHomeAddition: String, CaseIterable, Identifiable {
    case deviceOrIntegration = "device_or_integration"
    case automation
    case area
    case person

    var id: String { rawValue }

    var title: String {
        switch self {
        case .deviceOrIntegration: L10n.NativeHome.Menu.Add.device
        case .automation: L10n.NativeHome.Menu.Add.automation
        case .area: L10n.NativeHome.Menu.Add.area
        case .person: L10n.NativeHome.Menu.Add.person
        }
    }

    var icon: MaterialDesignIcons {
        switch self {
        case .deviceOrIntegration: .devicesIcon
        case .automation: .robotIcon
        case .area: .sofaIcon
        case .person: .accountIcon
        }
    }
}
