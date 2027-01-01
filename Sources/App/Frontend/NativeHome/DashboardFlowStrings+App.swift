import HADashboardPanelsKit
import Shared

extension DashboardFlowStrings {
    /// The words of the pages that run data entry flows, in the user's language.
    static var app: DashboardFlowStrings {
        var strings = DashboardFlowStrings()
        strings.submit = FrontendStrings.uiCommonSubmit
        strings.next = FrontendStrings.uiPanelConfigIntegrationsConfigFlowNext
        strings.close = L10n.closeLabel
        strings.finish = FrontendStrings.uiPanelConfigIntegrationsConfigFlowFinish
        strings.cancel = L10n.cancelLabel
        strings.error = FrontendStrings.uiPanelConfigIntegrationsConfigFlowError
        strings.failed = L10n.NativeHome.Flow.failed
        strings.openWebsite = FrontendStrings.uiPanelConfigIntegrationsConfigFlowExternalStepOpenSite
        strings.externalDescription = FrontendStrings.uiPanelConfigIntegrationsConfigFlowExternalStepDescription
        // A format the page fills in with what was made.
        strings.createdConfig = FrontendStrings.format(
            FrontendStrings.uiPanelConfigIntegrationsConfigFlowCreatedConfig,
            ["name": "%@"]
        )
        strings.deviceName = FrontendStrings.uiPanelConfigIntegrationsConfigFlowDeviceName
        strings.area = FrontendStrings.uiComponentsAreaPickerArea
        // Formats the page fills in with what the server said.
        strings.deviceNotSaved = FrontendStrings.format(
            FrontendStrings.uiPanelConfigIntegrationsConfigFlowErrorSavingDevice,
            ["error": "%@"]
        )
        strings.entityNotSaved = FrontendStrings.format(
            FrontendStrings.uiPanelConfigIntegrationsConfigFlowErrorSavingEntity,
            ["error": "%@"]
        )
        strings.optionsSaved = FrontendStrings.uiDialogsOptionsFlowSuccessDescription
        strings.repaired = FrontendStrings.uiDialogsRepairFlowSuccessDescription
        strings.aborted = FrontendStrings.uiPanelConfigIntegrationsConfigFlowAborted
        strings.optionsTitle = FrontendStrings.uiDialogsHelperSettingsInputSelectOptions
        strings.repairTitle = FrontendStrings.uiDialogsRepairFlowFormHeader
        strings.inProgress = L10n.NativeHome.Flow.inProgress
        strings.requiredFieldsMissing = FrontendStrings.uiPanelConfigIntegrationsConfigFlowNotAllRequiredFields
        strings.previewUnavailable = L10n.NativeHome.Flow.previewUnavailable
        strings.addIntegration = FrontendStrings.uiPanelConfigIntegrationsAddIntegration
        strings.createHelper = FrontendStrings.uiPanelConfigHelpersPickerCreateHelper
        strings.configure = FrontendStrings.uiPanelConfigIntegrationsConfigure
        strings.noResults = FrontendStrings.uiPanelConfigIntegrationsNoneFound
        return strings
    }
}
