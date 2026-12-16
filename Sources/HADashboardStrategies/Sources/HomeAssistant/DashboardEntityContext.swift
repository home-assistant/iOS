import Foundation
import HADashboardKit

/// Where an entity sits in the home: its registry entry, device, area and floor. The frontend's
/// `EntityContext`.
public struct DashboardEntityContext: Equatable, Sendable {
    public let entry: DashboardEntityRegistryEntry?
    public let device: DashboardDevice?
    public let area: DashboardArea?
    public let floor: DashboardFloor?
}
