import HADashboardPanelsKit
import Shared

extension AutomationsSceneStrings {
    /// The scene editor's words in the user's language, from the app's translations.
    static var app: AutomationsSceneStrings {
        var strings = AutomationsSceneStrings()
        strings.newScene = FrontendStrings.uiPanelConfigSceneEditorDefaultName
        strings.name = FrontendStrings.uiPanelConfigSceneEditorName
        strings.icon = FrontendStrings.uiPanelConfigSceneEditorIcon
        strings.missingName = FrontendStrings.uiPanelConfigSceneEditorMissingName
        strings.notEditable = FrontendStrings.uiPanelConfigSceneEditorLoadErrorNotEditable
        strings.reviewMode = FrontendStrings.uiPanelConfigSceneEditorReviewMode
        strings.reviewModeDetail = FrontendStrings.uiPanelConfigSceneEditorReviewModeDetail
        strings.liveEdit = FrontendStrings.uiPanelConfigSceneEditorLiveEdit
        strings.liveEditDetail = FrontendStrings.uiPanelConfigSceneEditorLiveEditDetail
        strings.enterLiveUnsaved = FrontendStrings.uiPanelConfigSceneEditorEnterLiveModeUnsaved
        strings.saveBeforeLive = FrontendStrings.uiPanelConfigSceneEditorSaveBeforeLive
        strings.switchToReview = FrontendStrings.uiPanelConfigSceneEditorSwitchToReviewMode
        strings.unsavedTitle = FrontendStrings.uiPanelConfigSceneEditorUnsavedConfirmTitle
        strings.unsavedText = FrontendStrings.uiPanelConfigSceneEditorUnsavedConfirmText
        strings.apply = FrontendStrings.uiCommonApply
        strings.deleteScene = FrontendStrings.uiPanelConfigScenePickerDeleteScene
        strings.duplicateScene = FrontendStrings.uiPanelConfigScenePickerDuplicateScene
        strings.duplicateSuffix = FrontendStrings.uiPanelConfigLovelaceDashboardsPickerDuplicate
        strings.deleteTitle = FrontendStrings.uiPanelConfigScenePickerDeleteConfirmTitle
        strings.devicesHeader = FrontendStrings.uiPanelConfigSceneEditorDevicesHeader
        strings.devicesIntroduction = FrontendStrings.uiPanelConfigSceneEditorDevicesIntroduction
        strings.devicesIntroductionReview = FrontendStrings.uiPanelConfigSceneEditorDevicesIntroductionReview
        strings.addDevice = FrontendStrings.uiPanelConfigSceneEditorDevicesAdd
        strings.entitiesHeader = FrontendStrings.uiPanelConfigSceneEditorEntitiesHeader
        strings.entitiesIntroduction = FrontendStrings.uiPanelConfigSceneEditorEntitiesIntroduction
        strings.entitiesIntroductionReview = FrontendStrings.uiPanelConfigSceneEditorEntitiesIntroductionReview
        strings.removeDevice = FrontendStrings.uiPanelConfigSceneEditorDevicesDelete
        strings.removeEntity = FrontendStrings.uiPanelConfigSceneEditorEntitiesDelete
        strings.addEntity = FrontendStrings.uiPanelConfigSceneEditorEntitiesAdd
        strings.entitiesWithoutDevice = FrontendStrings.uiPanelConfigSceneEditorEntitiesWithoutDevice
        return strings
    }
}
