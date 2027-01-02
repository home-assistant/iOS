import Foundation

/// Something picked in the media browser that plays or shows on this device, from the address the
/// server resolved it to.
struct DashboardMediaLocalItem: Identifiable {
    let id = UUID()
    let title: String
    let url: URL
    let isImage: Bool
}
