import HADashboardUIKit
import Shared

extension DashboardSearchKind {
    /// What the section of results of this kind is called.
    var sectionTitle: String {
        switch self {
        case .page: L10n.NativeHome.Search.Section.pages
        case .setting: L10n.NativeHome.Search.Section.settings
        case .entity: L10n.NativeHome.Search.Section.entities
        case .device: L10n.NativeHome.Search.Section.devices
        case .area: L10n.NativeHome.Search.Section.areas
        }
    }
}
