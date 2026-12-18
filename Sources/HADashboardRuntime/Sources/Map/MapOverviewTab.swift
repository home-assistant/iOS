import Foundation

/// The tabs of the map dashboard's overview drawer, in the frontend's order.
public enum MapOverviewTab: String, CaseIterable, Sendable {
    case people
    case devices
    case zones
}
