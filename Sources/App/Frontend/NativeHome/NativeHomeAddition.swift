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
        case .deviceOrIntegration: FrontendStrings.uiPanelLovelaceMenuAddDeviceOrIntegration
        case .automation: FrontendStrings.uiPanelLovelaceMenuCreateAutomation
        case .area: FrontendStrings.uiPanelLovelaceMenuCreateArea
        case .person: FrontendStrings.uiPanelLovelaceMenuAddPerson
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
