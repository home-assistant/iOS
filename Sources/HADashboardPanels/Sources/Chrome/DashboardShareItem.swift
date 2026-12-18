import Foundation

/// Something a page hands to the system's share sheet: a file it wrote, for one.
public struct DashboardShareItem: Identifiable {
    public let id = UUID()
    public let items: [Any]

    public init(items: [Any]) {
        self.items = items
    }
}
