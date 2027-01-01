import HADashboardRuntimeKit
import HADashboardUIKit

/// The section of a grid a card is in, which gives it a size of its own.
struct DashboardConfigGridPlace: Equatable {
    /// How many columns of the view the section spans.
    let sectionSpan: Int

    init(sectionSpan: Int) {
        self.sectionSpan = sectionSpan
    }

    /// Nothing for a card that is in no section, or in a section that lays its cards out otherwise.
    @MainActor
    init?(card path: DashboardConfigPath, in document: DashboardDocument) {
        let segments = path.segments
        guard segments.count > 3,
              case .key("views") = segments[0], case let .index(view) = segments[1],
              case .key("sections") = segments[2], case let .index(section) = segments[3],
              let config = try? document.value(at: .section(section, inView: view)),
              ["", "grid"].contains(config["type"]?.stringValue ?? "") else {
            return nil
        }
        self.sectionSpan = config["column_span"]?.intValue ?? 1
    }
}
