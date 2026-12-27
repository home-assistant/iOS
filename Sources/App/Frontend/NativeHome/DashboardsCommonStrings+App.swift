import HADashboardPanelsKit
import Shared

extension DashboardsCommonStrings {
    /// The words the dashboards' pages share in the user's language, from the app's translations.
    static var app: DashboardsCommonStrings {
        var strings = DashboardsCommonStrings()
        strings.ok = FrontendStrings.uiCommonOk
        strings.cancel = FrontendStrings.uiCommonCancel
        strings.delete = FrontendStrings.uiPanelConfigLovelaceDashboardsDetailDelete
        strings.save = FrontendStrings.uiCommonSave
        strings.reset = FrontendStrings.uiCommonReset
        strings.menu = FrontendStrings.uiCommonMenu
        strings.close = FrontendStrings.uiCommonClose
        strings.add = FrontendStrings.uiPanelConfigEnergySuggestionsAdd
        strings.edit = FrontendStrings.uiPanelConfigLovelaceDashboardsPickerEdit
        strings.next = FrontendStrings.uiCommonNext
        strings.back = FrontendStrings.uiPanelConfigZwaveJsCommonBack
        strings.remove = FrontendStrings.uiCommonRemove
        strings.unknownError = FrontendStrings.uiPanelConfigDevicesUnknownError
        strings.failedToLoad = L10n.NativeHome.Dashboards.Common.failedToLoad
        return strings
    }
}
