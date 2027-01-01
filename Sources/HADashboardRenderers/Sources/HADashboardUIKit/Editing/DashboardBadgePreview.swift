import SwiftUI

/// A badge as a dashboard draws it, for the dashboard's editor: always there, whatever its conditions
/// say. One that is not drawn yet is there by the name of its type.
public struct DashboardBadgePreview: View {
    private let badge: HADashboardBadge

    public init(badge: HADashboardBadge) {
        self.badge = badge
    }

    public var body: some View {
        switch badge.content {
        case .entity, .shortcut, .alert:
            DashboardBadgeView(badge: Self.shown(badge))
        case .stateLabel, .entityFilter, .energyTotal, .error, .unknown:
            HABadge(badge.raw["type"]?.stringValue ?? badge.type, icon: .helpCircleOutlineIcon)
        }
    }

    /// The badge without its conditions.
    static func shown(_ badge: HADashboardBadge) -> HADashboardBadge {
        guard !badge.visibility.isEmpty, var raw = badge.raw.objectValue else {
            return badge
        }
        raw["visibility"] = nil
        return HADashboardParser.badge(from: .object(raw))
    }
}

#Preview {
    HStack {
        DashboardBadgePreview(badge: HADashboardParser.badge(from: ["type": "entity", "entity": "light.ceiling"]))
        DashboardBadgePreview(badge: HADashboardParser.badge(from: ["type": "custom:mine"]))
    }
    .padding()
    .environmentObject(DashboardPreviewFixtures.context)
}
