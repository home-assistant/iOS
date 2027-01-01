import Foundation

/// An entry of the activity whose details are open, for a sheet to be presented for.
public struct DashboardLogbookEntryTarget: Identifiable {
    public let id = UUID()
    public let entry: HADashboardValue

    public init(entry: HADashboardValue) {
        self.entry = entry
    }
}
