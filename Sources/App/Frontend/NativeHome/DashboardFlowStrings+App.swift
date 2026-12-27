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
        strings.success = FrontendStrings.uiPanelConfigIntegrationsConfigFlowSuccess
        // A format the page fills in with what was made.
        strings.createdConfig = FrontendStrings.format(
            FrontendStrings.uiPanelConfigIntegrationsConfigFlowCreatedConfig,
            ["name": "%@"]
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
        strings.searchIntegrations = L10n.NativeHome.Flow.searchIntegrations
        strings.yamlOnly = { L10n.NativeHome.Flow.yamlOnly($0) }
        strings.supportedBy = { L10n.NativeHome.Flow.supportedBy($0, $1) }
        strings.createHelper = FrontendStrings.uiPanelConfigHelpersPickerCreateHelper
        strings.configure = FrontendStrings.uiPanelConfigIntegrationsConfigure
        strings.custom = FrontendStrings.uiPanelConfigIntegrationsConfigEntryCustomIntegration
        strings.noResults = FrontendStrings.uiPanelConfigIntegrationsNoneFound
        return strings
    }
}
