#if !os(macOS)
/// A group of items under one heading.
struct CarPlayDashboardSection: Equatable {
    var title: String?
    var items: [CarPlayDashboardItem] = []
}
#endif
