import HADashboardRuntimeKit
import HADashboardUIKit
import SwiftUI

extension DashboardSelectorViews {
    /// The fields of a card's form that are editors of their own.
    static let dashboardConfig = DashboardSelectorViews { request in
        switch request.selector {
        case let .uiCardFeatures(options):
            AnyView(DashboardConfigFeaturesField(request: request, types: options["types"]?.stringArrayValue))
        case let .uiCondition(options):
            AnyView(DashboardConfigConditionsField(request: request, isFilter: options["filter"]?.boolValue == true))
        case .unknown(type: "perform_action", _):
            AnyView(DashboardConfigPerformActionField(request: request))
        case let .unknown(type, options):
            field(DashboardEditorSelectorType(rawValue: type) ?? .unknown, options: options, request: request)
        default:
            nil
        }
    }

    @MainActor
    private static func field(
        _ type: DashboardEditorSelectorType,
        options: HADashboardValue,
        request: DashboardSelectorRequest
    ) -> AnyView? {
        switch type {
        case .rows:
            AnyView(DashboardConfigRowsField(
                request: request,
                kind: options["item"]?.stringValue.flatMap(DashboardConfigFormKind.init) ?? .row,
                picker: options["picker"].flatMap { HADashboardSelector($0) }
            ))
        case .cards: AnyView(DashboardConfigCardsField(request: request))
        case .card: AnyView(DashboardConfigCardField(request: request))
        case .headerFooter:
            AnyView(DashboardConfigHeaderFooterField(
                request: request,
                place: options["place"]?.stringValue ?? "header"
            ))
        case .areaControls: AnyView(DashboardConfigAreaControlsField(request: request))
        case .users: AnyView(DashboardConfigUsersField(request: request))
        case .info: AnyView(DashboardConfigInfoField(request: request, options: options))
        case .entityTypes: AnyView(DashboardConfigEntityTypesField(request: request))
        case .maxColumns: AnyView(DashboardConfigMaxColumnsField(request: request))
        case .unknown: nil
        }
    }
}
