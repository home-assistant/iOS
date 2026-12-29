import Foundation
import HADashboardPanelsKit
import Shared

/// The groups a search in "Add integration" lists what it found in, in the frontend's order.
enum AddIntegrationSearchSection: String, CaseIterable, Identifiable {
    case brand
    case integration
    case helper

    /// How many a group shows before "Show more" (`MAX_SEARCH_ITEMS_PER_SECTION`).
    static let shownAtFirst = 5

    var id: String { rawValue }

    var title: String {
        switch self {
        case .brand: FrontendStrings.uiPanelConfigIntegrationsSearchSectionBrand
        case .integration: FrontendStrings.uiPanelConfigIntegrationsSearchSectionIntegration
        case .helper: FrontendStrings.uiPanelConfigIntegrationsSearchSectionHelper
        }
    }

    func found(in results: IntegrationSearchResults) -> [IntegrationDescription] {
        switch self {
        case .brand: results.brands
        case .integration: results.integrations
        case .helper: results.helpers
        }
    }

    /// How many of what was found are left out: a single one is shown rather than counted.
    static func hiddenCount(of found: Int, isExpanded: Bool) -> Int {
        isExpanded || found <= shownAtFirst + 1 ? 0 : found - shownAtFirst
    }
}
