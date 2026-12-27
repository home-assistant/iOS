import HADashboardPanelsKit
import Shared

private typealias Words = L10n.NativeHome.Registries

extension RegistriesStrings {
    /// The registries' editors' words in the user's language, from the app's translations.
    static var app: RegistriesStrings {
        var strings = RegistriesStrings()
        strings.helpers = .app
        strings.devices = .app
        strings.entries = .app
        strings.entities = .app
        strings.cancel = FrontendStrings.uiPanelConfigCloudLoginCancel
        strings.save = FrontendStrings.uiPanelConfigSceneEditorSave
        strings.create = FrontendStrings.uiPanelConfigHelpersDialogCreate
        strings.update = FrontendStrings.uiPanelConfigDevicesUpdate
        strings.delete = FrontendStrings.uiPanelConfigAreasEditorDelete
        strings.add = FrontendStrings.uiPanelConfigAppsRegistriesAdd
        strings.remove = FrontendStrings.uiPanelConfigAppsRegistriesRemove
        strings.edit = FrontendStrings.uiPanelConfigLovelaceDashboardsPickerEdit
        strings.close = FrontendStrings.uiPanelConfigIntegrationsConfigFlowClose
        strings.ok = FrontendStrings.uiCommonOk
        strings.unknownError = FrontendStrings.uiPanelConfigAreasEditorUnknownError
        strings.editItem = { FrontendStrings.format(FrontendStrings.uiCommonEditItem, ["name": $0]) }
        strings.loadFailed = Words.loadFailed
        strings.required = FrontendStrings.uiPanelConfigZoneDetailRequiredErrorMsg
        strings.labels = FrontendStrings.uiComponentsLabelPickerLabels
        strings.addAlias = FrontendStrings.uiDialogsAliasesAdd
        strings.colorName = { color in
            switch color {
            case .primary: Words.ColorName.primary
            case .accent: Words.ColorName.accent
            case .red: FrontendStrings.uiComponentsColorPickerColorsRed
            case .pink: FrontendStrings.uiComponentsColorPickerColorsPink
            case .purple: FrontendStrings.uiComponentsColorPickerColorsPurple
            case .deepPurple: FrontendStrings.uiComponentsColorPickerColorsDeepPurple
            case .indigo: FrontendStrings.uiComponentsColorPickerColorsIndigo
            case .blue: FrontendStrings.uiComponentsColorPickerColorsBlue
            case .lightBlue: FrontendStrings.uiComponentsColorPickerColorsLightBlue
            case .cyan: FrontendStrings.uiComponentsColorPickerColorsCyan
            case .teal: FrontendStrings.uiComponentsColorPickerColorsTeal
            case .green: FrontendStrings.uiComponentsColorPickerColorsGreen
            case .lightGreen: FrontendStrings.uiComponentsColorPickerColorsLightGreen
            case .lime: FrontendStrings.uiComponentsColorPickerColorsLime
            case .yellow: FrontendStrings.uiComponentsColorPickerColorsYellow
            case .amber: FrontendStrings.uiComponentsColorPickerColorsAmber
            case .orange: FrontendStrings.uiComponentsColorPickerColorsOrange
            case .deepOrange: FrontendStrings.uiComponentsColorPickerColorsDeepOrange
            case .brown: FrontendStrings.uiComponentsColorPickerColorsBrown
            case .lightGrey: FrontendStrings.uiComponentsColorPickerColorsLightGrey
            case .grey: FrontendStrings.uiComponentsColorPickerColorsGrey
            case .darkGrey: FrontendStrings.uiComponentsColorPickerColorsDarkGrey
            case .blueGrey: FrontendStrings.uiComponentsColorPickerColorsBlueGrey
            case .black: FrontendStrings.uiComponentsColorPickerColorsBlack
            case .white: FrontendStrings.uiComponentsColorPickerColorsWhite
            case .unknown: ""
            }
        }
        strings.pictureAdd = FrontendStrings.uiComponentsPictureUploadLabel
        strings.pictureClear = FrontendStrings.uiComponentsPictureUploadClearPicture
        strings.pictureCrop = FrontendStrings.uiDialogsImageCropperCrop
        strings.pictureCropTitle = FrontendStrings.uiDialogsImageCropperCropImage
        strings.pictureCurrent = FrontendStrings.uiComponentsPictureUploadCurrentImageAlt
        strings.pictureFormats = FrontendStrings.uiComponentsPictureUploadSupportedFormats
        strings.pictureLoadError = FrontendStrings.uiDialogsImageCropperLoadError
        strings.pictureTooLarge = { FrontendStrings.format(FrontendStrings.uiCommonUploadImageTooLarge, ["name": $0]) }
        strings.pictureUnsupported = FrontendStrings.uiComponentsPictureUploadUnsupportedFormat
        strings.pictureUseOriginal = FrontendStrings.uiDialogsImageCropperUseOriginal
        strings.areasTitle = FrontendStrings.uiPanelConfigFloorsEditorAreasSection
        strings.addToHome = FrontendStrings.uiPanelConfigAreasPickerAddDialogTitle
        strings.floor = FrontendStrings.uiPanelConfigAreasEditorFloor
        strings.floorDescription = FrontendStrings.uiPanelConfigAreasPickerAddDialogFloorDescription
        strings.area = FrontendStrings.uiComponentsAreaPickerArea
        strings.areaDescription = FrontendStrings.uiPanelConfigAreasPickerAddDialogAreaDescription
        strings.areasNone = FrontendStrings.uiPanelConfigAreasPickerNoAreas
        strings.areasOther = FrontendStrings.uiPanelConfigAreasPickerOtherAreas
        strings.areaCreate = FrontendStrings.uiPanelConfigAreasEditorCreateArea
        strings.areaUpdate = FrontendStrings.uiPanelConfigAreasEditorUpdateArea
        strings.areaEdit = FrontendStrings.uiPanelConfigAreasEditArea
        strings.areaSettings = FrontendStrings.uiPanelConfigAreasEditSettings
        strings.areaId = FrontendStrings.uiPanelConfigAreasEditorAreaId
        strings.areaName = FrontendStrings.uiPanelConfigAreasEditorName
        strings.areaIcon = FrontendStrings.uiPanelConfigAreasEditorIcon
        strings.areaFloor = FrontendStrings.uiPanelConfigAreasEditorFloor
        strings.areaAddLabels = FrontendStrings.uiPanelConfigAreasEditorAddLabels
        strings.areaNameRequired = FrontendStrings.uiPanelConfigAreasEditorNameRequired
        strings.areaPicture = FrontendStrings.uiPanelLovelaceEditorCardPictureName
        strings.areaPictureHelper = Words.areaPictureHelper
        strings.areaAddPicture = FrontendStrings.uiPanelConfigAreasAddPicture
        strings.areaAliases = FrontendStrings.uiPanelConfigAreasEditorAliasesSection
        strings.areaAliasesDescription = FrontendStrings.uiPanelConfigAreasEditorAliasesDescription
        strings.areaRelatedSensors = FrontendStrings.uiPanelConfigAreasEditorRelatedEntitiesSection
        strings.areaTemperature = FrontendStrings.uiPanelConfigAreasEditorTemperatureEntity
        strings.areaTemperatureDescription = FrontendStrings.uiPanelConfigAreasEditorTemperatureEntityDescription
        strings.areaHumidity = FrontendStrings.uiPanelConfigAreasEditorHumidityEntity
        strings.areaHumidityDescription = FrontendStrings.uiPanelConfigAreasEditorHumidityEntityDescription
        strings.areaOccupancy = FrontendStrings.uiPanelConfigAreasEditorOccupancyEntity
        strings.areaOccupancyDescription = FrontendStrings.uiPanelConfigAreasEditorOccupancyEntityDescription
        strings.areaDeleteTitle = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigIntegrationsConfigEntryDeleteConfirmTitle,
            ["title": $0]
        ) }
        strings.areaDeleteText = FrontendStrings.uiPanelConfigAreasDeleteConfirmationText
        strings.areaNotFound = FrontendStrings.uiComponentsTargetPickerAreaNotFound
        strings.reorder = FrontendStrings.uiPanelConfigAreasPickerReorder
        strings.reorderTitle = FrontendStrings.uiPanelConfigAreasDialogReorderFloorsAreasTitle
        strings.reorderFailed = FrontendStrings.uiPanelConfigAreasDialogReorderFailed
        strings.reorderEmptyFloor = FrontendStrings.uiPanelConfigAreasDialogEmptyFloor
        strings.floorCreate = FrontendStrings.uiPanelConfigFloorsEditorCreateFloor
        strings.floorUpdate = FrontendStrings.uiPanelConfigFloorsEditorUpdateFloor
        strings.floorEdit = FrontendStrings.uiPanelConfigAreasPickerFloorEditFloor
        strings.floorDelete = FrontendStrings.uiPanelConfigAreasPickerFloorDeleteFloor
        strings.floorId = FrontendStrings.uiPanelConfigFloorsEditorFloorId
        strings.floorName = FrontendStrings.uiPanelConfigAreasEditorName
        strings.floorLevel = FrontendStrings.uiPanelConfigFloorsEditorLevel
        strings.floorLevelHelper = FrontendStrings.uiPanelConfigFloorsEditorLevelHelper
        strings.floorNameRequired = FrontendStrings.uiPanelConfigAreasEditorNameRequired
        strings.floorAreas = FrontendStrings.uiPanelConfigFloorsEditorAreasSection
        strings.floorAreasDescription = FrontendStrings.uiPanelConfigFloorsEditorAreasDescription
        strings.floorAddArea = FrontendStrings.uiPanelConfigFloorsEditorAddArea
        strings.floorAliases = FrontendStrings.uiPanelConfigAreasEditorAliasesSection
        strings.floorAliasesDescription = FrontendStrings.uiPanelConfigFloorsEditorAliasesDescription
        strings.floorDeleteTitle = FrontendStrings.uiPanelConfigAreasPickerFloorConfirmDelete
        strings.floorDeleteText = FrontendStrings.uiPanelConfigAreasPickerFloorConfirmDeleteText
        strings.labelsTitle = FrontendStrings.uiPanelConfigLabelsCaption
        strings.labelsNone = FrontendStrings.uiPanelConfigLabelsNoLabels
        strings.labelCreate = FrontendStrings.uiPanelConfigLabelsAddLabel
        strings.labelNew = FrontendStrings.uiDialogsLabelDetailNewLabel
        strings.labelName = FrontendStrings.uiPanelConfigAreasEditorName
        strings.labelIcon = FrontendStrings.uiPanelConfigAreasEditorIcon
        strings.labelColor = FrontendStrings.uiPanelConfigLabelsHeadersColor
        strings.labelDescription = FrontendStrings.uiPanelConfigAutomationEditorDescriptionLabel
        strings.labelDeleteTitle = FrontendStrings.uiPanelConfigLabelsConfirmDeleteTitle
        strings.labelDeleteText = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigLabelsConfirmDelete,
            ["label": $0]
        ) }
        strings.categoriesTitle = FrontendStrings.uiPanelLovelaceEditorStrategyDeviceCategories
        strings.categoriesNone = Words.categoriesNone
        strings.categoryEdit = FrontendStrings.uiPanelConfigAutomationPickerEditCategory
        strings.categoryDelete = FrontendStrings.uiPanelConfigCategoryEditorDelete
        strings.categoryAdd = FrontendStrings.uiPanelConfigAutomationEditorDialogAddCategory
        strings.categoryCreate = FrontendStrings.uiPanelConfigCategoryEditorCreate
        strings.categoryName = FrontendStrings.uiPanelConfigCategoryEditorName
        strings.categoryIcon = FrontendStrings.uiPanelConfigCategoryEditorIcon
        strings.categoryUnknownError = FrontendStrings.uiPanelConfigCategoryEditorUnknownError
        strings.categoryDeleteTitle = FrontendStrings.uiPanelConfigCategoryEditorConfirmDelete
        strings.categoryDeleteText = FrontendStrings.uiPanelConfigCategoryEditorConfirmDeleteText
        strings.categoryScope = { value in
            switch value {
            case .automation: FrontendStrings.uiPanelConfigToolsTabsYamlSectionReloadingAutomation
            case .scene: FrontendStrings.uiPanelConfigToolsTabsYamlSectionReloadingScene
            case .script: FrontendStrings.uiPanelConfigToolsTabsYamlSectionReloadingScript
            case .helpers: FrontendStrings.uiPanelConfigAutomationEditorHelpers
            }
        }
        strings.tagsTitle = FrontendStrings.uiPanelConfigDashboardTagsMain
        strings.tagsNone = FrontendStrings.uiPanelConfigTagNoTags
        strings.tagAdd = FrontendStrings.uiPanelConfigTagAddTag
        strings.tagNeverScanned = FrontendStrings.uiPanelConfigTagNeverScanned
        strings.tagNew = FrontendStrings.uiPanelConfigTagDetailNewTag
        strings.tagDetails = FrontendStrings.uiPanelConfigTagDetailTagDetails
        strings.tagName = FrontendStrings.uiPanelConfigTagDetailName
        strings.tagDescription = FrontendStrings.uiPanelConfigTagDetailDescription
        strings.tagId = FrontendStrings.uiPanelConfigTagDetailTagId
        strings.tagIdPlaceholder = FrontendStrings.uiPanelConfigTagDetailTagIdPlaceholder
        strings.tagUseCustomId = FrontendStrings.uiPanelConfigTagDetailUseCustomId
        strings.tagCustomIdWarning = Words.tagCustomIdWarning
        strings.tagUsage = Words.tagUsage
        strings.tagDeleteTitle = FrontendStrings.uiPanelConfigTagConfirmDeleteTitle
        strings.tagDeleteText = { FrontendStrings.format(FrontendStrings.uiPanelConfigTagConfirmDelete, ["tag": $0]) }
        strings.tagQRCode = { FrontendStrings.format(FrontendStrings.uiPanelConfigTagQrCodeImage, ["name": $0]) }
        strings.peopleTitle = FrontendStrings.uiPanelConfigDashboardPeopleMain
        strings.peopleNone = FrontendStrings.uiPanelConfigPersonNoPersonsCreatedYet
        strings.peopleYAMLNote = FrontendStrings.uiPanelConfigPersonNoteAboutPersonsConfiguredInYaml
        strings.personAdd = FrontendStrings.uiPanelConfigPersonAddPerson
        strings.personName = FrontendStrings.uiPanelConfigPersonDetailName
        strings.personNameRequired = FrontendStrings.uiPanelConfigAreasEditorNameRequired
        strings.personPicture = FrontendStrings.uiPanelLovelaceEditorCardPictureName
        strings.personLinkedUser = FrontendStrings.uiPanelConfigPersonDetailLinkedUser
        strings.personNoUser = FrontendStrings.uiPanelConfigBackupDataAppsNone
        strings.personDeviceTrackersIntro = FrontendStrings.uiPanelConfigPersonDetailDeviceTrackerIntro
        strings.personNoDeviceTrackers = FrontendStrings.uiPanelConfigPersonDetailNoDeviceTrackerAvailableIntro
        strings.personTrackDevice = FrontendStrings.uiPanelConfigPersonDetailDeviceTrackerPicked
        strings.personPickDevice = FrontendStrings.uiPanelConfigPersonDetailDeviceTrackerPick
        strings.personAllowLogin = FrontendStrings.uiPanelConfigPersonDetailAllowLogin
        strings.personAllowLoginDescription = FrontendStrings.uiPanelConfigPersonDetailAllowLoginDescription
        strings.personDeleteTitle = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigPersonConfirmDeleteTitle,
            ["name": $0]
        ) }
        strings.personDeleteText = FrontendStrings.uiPanelConfigPersonConfirmDeleteText
        strings.personDeleteUserTitle = FrontendStrings.uiPanelConfigPersonDetailConfirmDeleteUserTitle
        strings.personDeleteUserText = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigPersonDetailConfirmDeleteUserText,
            ["name": $0]
        ) }
        strings.zonesTitle = FrontendStrings.uiPanelLovelaceCardsMapOverviewZones
        strings.zonesNone = FrontendStrings.uiPanelConfigZoneNoZonesCreatedYet
        strings.zonesYAMLNote = FrontendStrings.uiPanelConfigZoneConfiguredInYaml
        strings.zoneCreate = FrontendStrings.uiPanelConfigZoneCreateZone
        strings.zoneNew = FrontendStrings.uiPanelConfigZoneDetailNewZone
        strings.zoneName = FrontendStrings.uiPanelConfigZoneDetailName
        strings.zoneIcon = FrontendStrings.uiPanelConfigZoneDetailIcon
        strings.zoneIconError = FrontendStrings.uiPanelConfigZoneDetailIconErrorMsg
        strings.zoneLocation = FrontendStrings.uiPanelConfigZoneDetailLocation
        strings.zoneRadius = FrontendStrings.uiPanelConfigZoneDetailRadius
        strings.zoneLatitude = FrontendStrings.uiPanelConfigZoneDetailLatitude
        strings.zoneLongitude = FrontendStrings.uiPanelConfigZoneDetailLongitude
        strings.zonePassive = FrontendStrings.uiPanelConfigZoneDetailPassive
        strings.zonePassiveNote = FrontendStrings.uiPanelConfigZoneDetailPassiveNote
        strings.zoneDeleteText = FrontendStrings.uiPanelConfigZoneConfirmDelete
        strings.zoneCannotEdit = FrontendStrings.uiPanelConfigZoneCanNotEdit
        strings.zoneHomeLocation = FrontendStrings.uiPanelConfigZoneCoreLocationDialog
        strings.metres = Words.metres
        strings.usersTitle = FrontendStrings.uiPanelConfigMatterLockUsersTitle
        strings.userAdd = FrontendStrings.uiPanelConfigUsersPickerAddUser
        strings.userView = FrontendStrings.uiPanelConfigUsersEditorCaption
        strings.userDisplayName = FrontendStrings.uiPanelConfigEnergyDeviceConsumptionDialogDisplayName
        strings.userUsername = FrontendStrings.uiPanelConfigAppsRegistriesUsername
        strings.userPassword = FrontendStrings.uiPanelConfigUsersAddUserPassword
        strings.userPasswordConfirm = FrontendStrings.uiPanelConfigUsersAddUserPasswordConfirm
        strings.userPasswordsDoNotMatch = FrontendStrings.uiPanelConfigUsersAddUserPasswordNotMatch
        strings.userLocalOnly = FrontendStrings.uiPanelConfigUsersEditorLocalAccessOnly
        strings.userLocalOnlyDescription = FrontendStrings.uiPanelConfigUsersEditorLocalAccessOnlyDescription
        strings.userAdmin = FrontendStrings.uiPanelConfigUsersEditorAdmin
        strings.userAdminDescription = FrontendStrings.uiPanelConfigUsersEditorAdminDescription
        strings.userActive = FrontendStrings.uiPanelConfigUsersEditorActive
        strings.userActiveDescription = FrontendStrings.uiPanelConfigUsersEditorActiveDescription
        strings.userId = FrontendStrings.uiPanelConfigUsersEditorId
        strings.userOwner = FrontendStrings.uiPanelConfigUsersEditorOwner
        strings.userSystem = FrontendStrings.uiPanelConfigUsersEditorSystemGenerated
        strings.userSystemReadOnly = FrontendStrings.uiPanelConfigUsersEditorSystemGeneratedReadOnlyUsers
        strings.userLocal = FrontendStrings.uiPanelConfigUsersIsLocal
        strings.userNotActive = FrontendStrings.uiPanelConfigUsersIsNotActive
        strings.userUnnamed = FrontendStrings.uiPanelConfigUsersEditorUnnamedUser
        strings.userChangePassword = FrontendStrings.uiPanelConfigUsersEditorChangePassword
        strings.userChangeUsername = FrontendStrings.uiPanelConfigUsersEditorChangeUsername
        strings.userNewPassword = FrontendStrings.uiPanelConfigUsersChangePasswordNewPassword
        strings.userNewUsername = FrontendStrings.uiPanelConfigUsersChangeUsernameNewUsername
        strings.userChange = FrontendStrings.uiPanelConfigUsersChangeUsernameChange
        strings.userPasswordChanged = FrontendStrings.uiPanelConfigUsersChangePasswordPasswordChanged
        strings.userUsernameChanged = FrontendStrings.uiPanelConfigUsersChangeUsernameUsernameChanged
        strings.userChangeUsernameFailed = FrontendStrings.uiPanelConfigUsersChangeUsernameFailed
        strings.userDelete = FrontendStrings.uiPanelConfigUsersEditorDeleteUser
        strings.userDeleteTitle = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigIntegrationsConfigEntryDeleteConfirmTitle,
            ["title": $0]
        ) }
        strings.userDeleteText = FrontendStrings.uiPanelConfigUsersEditorConfirmUserDeletionText
        strings.userPrivilegesNote = FrontendStrings.uiPanelConfigUsersUsersPrivilegesNote
        strings.userGroup = { value in
            switch value {
            case .admin: FrontendStrings.groupsSystemAdmin
            case .users: FrontendStrings.uiPanelConfigUsersCaption
            case .readOnly: FrontendStrings.groupsSystemReadOnly
            case .unknown: ""
            }
        }
        return strings
    }
}
