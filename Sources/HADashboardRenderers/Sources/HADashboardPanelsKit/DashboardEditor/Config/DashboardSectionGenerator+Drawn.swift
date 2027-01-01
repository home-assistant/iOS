import HADashboardRuntimeKit
import HADashboardUIKit

extension DashboardSectionGenerator {
    /// A section of a configuration ready to be drawn, with the cards of an automatic one written out.
    ///
    /// - Returns: nothing for one whose strategy is not known here.
    func drawn(_ section: HADashboardValue) -> HADashboardSection? {
        guard let section = Self.isAutomatic(section) ? written(section) : section else {
            return nil
        }
        return HADashboardParser.view(from: ["type": "sections", "sections": .array([section])]).sections.first
    }
}
