import HADashboardPanelsKit
import Shared

private typealias Words = L10n.NativeHome.Automations.Scenes

extension AutomationsSceneStrings {
    /// The scene editor's words in the user's language, from the app's translations.
    static var app: AutomationsSceneStrings {
        var strings = AutomationsSceneStrings()
        strings.newScene = Words.newScene
        strings.name = Words.name
        strings.icon = Words.icon
        strings.missingName = Words.missingName
        strings.notEditable = Words.notEditable
        strings.reviewMode = Words.reviewMode
        strings.reviewModeDetail = Words.reviewModeDetail
        strings.liveEdit = Words.liveEdit
        strings.liveEditDetail = Words.liveEditDetail
        strings.enterLiveUnsaved = Words.enterLiveUnsaved
        strings.saveBeforeLive = Words.saveBeforeLive
        strings.switchToReview = Words.switchToReview
        strings.unsavedTitle = Words.unsavedTitle
        strings.unsavedText = Words.unsavedText
        strings.apply = Words.apply
        strings.deleteScene = Words.deleteScene
        strings.duplicateScene = Words.duplicateScene
        strings.duplicateSuffix = Words.duplicateSuffix
        strings.deleteTitle = Words.deleteTitle
        strings.devicesHeader = Words.devicesHeader
        strings.devicesIntroduction = Words.devicesIntroduction
        strings.devicesIntroductionReview = Words.devicesIntroductionReview
        strings.addDevice = Words.addDevice
        strings.entitiesHeader = Words.entitiesHeader
        strings.entitiesIntroduction = Words.entitiesIntroduction
        strings.entitiesIntroductionReview = Words.entitiesIntroductionReview
        strings.removeDevice = Words.removeDevice
        strings.removeEntity = Words.removeEntity
        strings.addEntity = Words.addEntity
        strings.entitiesWithoutDevice = Words.entitiesWithoutDevice
        return strings
    }
}
