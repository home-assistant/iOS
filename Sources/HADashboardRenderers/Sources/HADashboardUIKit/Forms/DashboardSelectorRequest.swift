import SwiftUI

/// One field a form asks for: what kind of value it takes, the value, and its words. What the view
/// of a selector is made from.
public struct DashboardSelectorRequest {
    public let selector: HADashboardSelector
    @Binding public var value: HADashboardValue?
    public let label: String
    public let helper: String?
    public let isRequired: Bool
    public let isDisabled: Bool
    /// What the form around the field knows that the field reads: the values of the fields its
    /// `context` names, and what the form itself was given (`filter_entity`: the card's entity).
    public let fieldContext: [String: HADashboardValue]
    /// What is meant while there is no value: a switch that is on unless somebody turns it off.
    public let placeholder: HADashboardValue?
    /// The words of a selector's translation key.
    public let localize: (String) -> String?

    public init(
        selector: HADashboardSelector,
        value: Binding<HADashboardValue?>,
        label: String,
        helper: String? = nil,
        isRequired: Bool = false,
        isDisabled: Bool = false,
        fieldContext: [String: HADashboardValue] = [:],
        placeholder: HADashboardValue? = nil,
        localize: @escaping (String) -> String? = { _ in nil }
    ) {
        self.selector = selector
        _value = value
        self.label = label
        self.helper = helper
        self.isRequired = isRequired
        self.isDisabled = isDisabled
        self.fieldContext = fieldContext
        self.placeholder = placeholder
        self.localize = localize
    }

    /// The label as a field says it that has no mark of its own for a required value.
    var markedLabel: String {
        isRequired ? "\(label)*" : label
    }

    /// The entity a field is about, under any of the keys the frontend's selectors read it from.
    public var contextEntityId: String? {
        for key in ["entity", "entity_id", "filter_entity", "icon_entity"] {
            if let entityId = fieldContext[key]?.stringArrayValue?.first, !entityId.isEmpty {
                return entityId
            }
        }
        return nil
    }
}
