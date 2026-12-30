import Shared

extension DashboardFormStrings {
    /// The words of a form's fields, in the user's language.
    static var app: DashboardFormStrings {
        var strings = DashboardFormStrings()
        strings.targetFloor = FrontendStrings.uiComponentsTargetPickerTypeFloor
        strings.targetArea = FrontendStrings.uiComponentsTargetPickerTypeArea
        strings.targetLabel = FrontendStrings.uiComponentsTargetPickerTypeLabel
        strings.targetDevice = FrontendStrings.uiComponentsTargetPickerTypeDevice
        strings.targetEntity = FrontendStrings.uiComponentsTargetPickerTypeEntity
        strings.unknownItem = FrontendStrings.uiComponentsComboBoxUnknownItem
        // The frontend's own keys for a place (`ui.components.selectors.location.*`) are references to
        // these, so they are the same words in every language.
        strings.latitude = FrontendStrings.uiPanelConfigZoneDetailLatitude
        strings.longitude = FrontendStrings.uiPanelConfigZoneDetailLongitude
        strings.radius = FrontendStrings.uiPanelConfigZoneDetailRadius
        strings.meters = FrontendStrings.uiPanelConfigCoreSectionCoreCoreConfigElevationMeters
        // A format the field fills in with what it is called.
        strings.fieldUnavailable = L10n.NativeHome.Form.fieldUnavailable("%@")
        strings.invalidJSON = L10n.NativeHome.Form.invalidJson
        return strings
    }
}
