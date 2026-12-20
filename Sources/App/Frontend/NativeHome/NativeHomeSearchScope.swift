import HADashboardUIKit
import Shared

/// What a search is narrowed to, as the frontend's quick bar narrows it by its sections.
enum NativeHomeSearchScope: String, CaseIterable, Hashable {
    case all
    case pages
    case entities
    case devices
    case areas

    var title: String {
        switch self {
        case .all: L10n.NativeHome.Search.Scope.all
        case .pages: L10n.NativeHome.Search.Scope.pages
        case .entities: L10n.NativeHome.Search.Scope.entities
        case .devices: L10n.NativeHome.Search.Scope.devices
        case .areas: L10n.NativeHome.Search.Scope.areas
        }
    }

    /// The kinds of result the scope lists. Pages take the settings with them.
    var kinds: Set<DashboardSearchKind> {
        switch self {
        case .all: Set(DashboardSearchKind.allCases)
        case .pages: [.page, .setting]
        case .entities: [.entity]
        case .devices: [.device]
        case .areas: [.area]
        }
    }

    /// The scopes someone can narrow to: devices and areas are an administrator's to search.
    static func available(isAdmin: Bool) -> [NativeHomeSearchScope] {
        isAdmin ? allCases : [.all, .pages, .entities]
    }
}
