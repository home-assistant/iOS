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
        strings.cancel = Words.cancel
        strings.save = Words.save
        strings.create = Words.create
        strings.update = Words.update
        strings.delete = Words.delete
        strings.add = Words.add
        strings.remove = Words.remove
        strings.edit = Words.edit
        strings.close = Words.close
        strings.ok = Words.ok
        strings.unknownError = Words.unknownError
        strings.editItem = { Words.editItem($0) }
        strings.loadFailed = Words.loadFailed
        strings.required = Words.required
        strings.labels = Words.labels
        strings.addAlias = Words.addAlias
        strings.colorName = { color in
            switch color {
            case .primary: Words.ColorName.primary
            case .accent: Words.ColorName.accent
            case .red: Words.ColorName.red
            case .pink: Words.ColorName.pink
            case .purple: Words.ColorName.purple
            case .deepPurple: Words.ColorName.deepPurple
            case .indigo: Words.ColorName.indigo
            case .blue: Words.ColorName.blue
            case .lightBlue: Words.ColorName.lightBlue
            case .cyan: Words.ColorName.cyan
            case .teal: Words.ColorName.teal
            case .green: Words.ColorName.green
            case .lightGreen: Words.ColorName.lightGreen
            case .lime: Words.ColorName.lime
            case .yellow: Words.ColorName.yellow
            case .amber: Words.ColorName.amber
            case .orange: Words.ColorName.orange
            case .deepOrange: Words.ColorName.deepOrange
            case .brown: Words.ColorName.brown
            case .lightGrey: Words.ColorName.lightGrey
            case .grey: Words.ColorName.grey
            case .darkGrey: Words.ColorName.darkGrey
            case .blueGrey: Words.ColorName.blueGrey
            case .black: Words.ColorName.black
            case .white: Words.ColorName.white
            case .unknown: ""
            }
        }
        strings.pictureAdd = Words.pictureAdd
        strings.pictureClear = Words.pictureClear
        strings.pictureCrop = Words.pictureCrop
        strings.pictureCropTitle = Words.pictureCropTitle
        strings.pictureCurrent = Words.pictureCurrent
        strings.pictureFormats = Words.pictureFormats
        strings.pictureLoadError = Words.pictureLoadError
        strings.pictureTooLarge = { Words.pictureTooLarge($0) }
        strings.pictureUnsupported = Words.pictureUnsupported
        strings.pictureUseOriginal = Words.pictureUseOriginal
        strings.areasTitle = Words.areasTitle
        strings.addToHome = Words.addToHome
        strings.floor = Words.floor
        strings.floorDescription = Words.floorDescription
        strings.area = Words.area
        strings.areaDescription = Words.areaDescription
        strings.areasNone = Words.areasNone
        strings.areasOther = Words.areasOther
        strings.areaCreate = Words.areaCreate
        strings.areaUpdate = Words.areaUpdate
        strings.areaEdit = Words.areaEdit
        strings.areaSettings = Words.areaSettings
        strings.areaId = Words.areaId
        strings.areaName = Words.areaName
        strings.areaIcon = Words.areaIcon
        strings.areaFloor = Words.areaFloor
        strings.areaAddLabels = Words.areaAddLabels
        strings.areaNameRequired = Words.areaNameRequired
        strings.areaPicture = Words.areaPicture
        strings.areaPictureHelper = Words.areaPictureHelper
        strings.areaAddPicture = Words.areaAddPicture
        strings.areaAliases = Words.areaAliases
        strings.areaAliasesDescription = Words.areaAliasesDescription
        strings.areaRelatedSensors = Words.areaRelatedSensors
        strings.areaTemperature = Words.areaTemperature
        strings.areaTemperatureDescription = Words.areaTemperatureDescription
        strings.areaHumidity = Words.areaHumidity
        strings.areaHumidityDescription = Words.areaHumidityDescription
        strings.areaOccupancy = Words.areaOccupancy
        strings.areaOccupancyDescription = Words.areaOccupancyDescription
        strings.areaDeleteTitle = { Words.areaDeleteTitle($0) }
        strings.areaDeleteText = Words.areaDeleteText
        strings.areaNotFound = Words.areaNotFound
        strings.reorder = Words.reorder
        strings.reorderTitle = Words.reorderTitle
        strings.reorderFailed = Words.reorderFailed
        strings.reorderEmptyFloor = Words.reorderEmptyFloor
        strings.floorCreate = Words.floorCreate
        strings.floorUpdate = Words.floorUpdate
        strings.floorEdit = Words.floorEdit
        strings.floorDelete = Words.floorDelete
        strings.floorId = Words.floorId
        strings.floorName = Words.floorName
        strings.floorLevel = Words.floorLevel
        strings.floorLevelHelper = Words.floorLevelHelper
        strings.floorNameRequired = Words.floorNameRequired
        strings.floorAreas = Words.floorAreas
        strings.floorAreasDescription = Words.floorAreasDescription
        strings.floorAddArea = Words.floorAddArea
        strings.floorAliases = Words.floorAliases
        strings.floorAliasesDescription = Words.floorAliasesDescription
        strings.floorDeleteTitle = Words.floorDeleteTitle
        strings.floorDeleteText = Words.floorDeleteText
        strings.labelsTitle = Words.labelsTitle
        strings.labelsNone = Words.labelsNone
        strings.labelCreate = Words.labelCreate
        strings.labelNew = Words.labelNew
        strings.labelName = Words.labelName
        strings.labelIcon = Words.labelIcon
        strings.labelColor = Words.labelColor
        strings.labelDescription = Words.labelDescription
        strings.labelDeleteTitle = Words.labelDeleteTitle
        strings.labelDeleteText = { Words.labelDeleteText($0) }
        strings.categoriesTitle = Words.categoriesTitle
        strings.categoriesNone = Words.categoriesNone
        strings.categoryEdit = Words.categoryEdit
        strings.categoryDelete = Words.categoryDelete
        strings.categoryAdd = Words.categoryAdd
        strings.categoryCreate = Words.categoryCreate
        strings.categoryName = Words.categoryName
        strings.categoryIcon = Words.categoryIcon
        strings.categoryUnknownError = Words.categoryUnknownError
        strings.categoryDeleteTitle = Words.categoryDeleteTitle
        strings.categoryDeleteText = Words.categoryDeleteText
        strings.categoryScope = { value in
            switch value {
            case .automation: Words.CategoryScope.automation
            case .scene: Words.CategoryScope.scene
            case .script: Words.CategoryScope.script
            case .helpers: Words.CategoryScope.helpers
            }
        }
        strings.tagsTitle = Words.tagsTitle
        strings.tagsNone = Words.tagsNone
        strings.tagAdd = Words.tagAdd
        strings.tagNeverScanned = Words.tagNeverScanned
        strings.tagNew = Words.tagNew
        strings.tagDetails = Words.tagDetails
        strings.tagName = Words.tagName
        strings.tagDescription = Words.tagDescription
        strings.tagId = Words.tagId
        strings.tagIdPlaceholder = Words.tagIdPlaceholder
        strings.tagUseCustomId = Words.tagUseCustomId
        strings.tagCustomIdWarning = Words.tagCustomIdWarning
        strings.tagUsage = Words.tagUsage
        strings.tagDeleteTitle = Words.tagDeleteTitle
        strings.tagDeleteText = { Words.tagDeleteText($0) }
        strings.tagQRCode = { Words.tagQrCode($0) }
        strings.peopleTitle = Words.peopleTitle
        strings.peopleNone = Words.peopleNone
        strings.peopleYAMLNote = Words.peopleYamlNote
        strings.personAdd = Words.personAdd
        strings.personName = Words.personName
        strings.personNameRequired = Words.personNameRequired
        strings.personPicture = Words.personPicture
        strings.personLinkedUser = Words.personLinkedUser
        strings.personNoUser = Words.personNoUser
        strings.personDeviceTrackersIntro = Words.personDeviceTrackersIntro
        strings.personNoDeviceTrackers = Words.personNoDeviceTrackers
        strings.personTrackDevice = Words.personTrackDevice
        strings.personPickDevice = Words.personPickDevice
        strings.personAllowLogin = Words.personAllowLogin
        strings.personAllowLoginDescription = Words.personAllowLoginDescription
        strings.personDeleteTitle = { Words.personDeleteTitle($0) }
        strings.personDeleteText = Words.personDeleteText
        strings.personDeleteUserTitle = Words.personDeleteUserTitle
        strings.personDeleteUserText = { Words.personDeleteUserText($0) }
        strings.zonesTitle = Words.zonesTitle
        strings.zonesNone = Words.zonesNone
        strings.zonesYAMLNote = Words.zonesYamlNote
        strings.zoneCreate = Words.zoneCreate
        strings.zoneNew = Words.zoneNew
        strings.zoneName = Words.zoneName
        strings.zoneIcon = Words.zoneIcon
        strings.zoneIconError = Words.zoneIconError
        strings.zoneLocation = Words.zoneLocation
        strings.zoneRadius = Words.zoneRadius
        strings.zoneLatitude = Words.zoneLatitude
        strings.zoneLongitude = Words.zoneLongitude
        strings.zonePassive = Words.zonePassive
        strings.zonePassiveNote = Words.zonePassiveNote
        strings.zoneDeleteText = Words.zoneDeleteText
        strings.zoneCannotEdit = Words.zoneCannotEdit
        strings.zoneHomeLocation = Words.zoneHomeLocation
        strings.metres = Words.metres
        strings.usersTitle = Words.usersTitle
        strings.userAdd = Words.userAdd
        strings.userView = Words.userView
        strings.userDisplayName = Words.userDisplayName
        strings.userUsername = Words.userUsername
        strings.userPassword = Words.userPassword
        strings.userPasswordConfirm = Words.userPasswordConfirm
        strings.userPasswordsDoNotMatch = Words.userPasswordsDoNotMatch
        strings.userLocalOnly = Words.userLocalOnly
        strings.userLocalOnlyDescription = Words.userLocalOnlyDescription
        strings.userAdmin = Words.userAdmin
        strings.userAdminDescription = Words.userAdminDescription
        strings.userActive = Words.userActive
        strings.userActiveDescription = Words.userActiveDescription
        strings.userId = Words.userId
        strings.userOwner = Words.userOwner
        strings.userSystem = Words.userSystem
        strings.userSystemReadOnly = Words.userSystemReadOnly
        strings.userLocal = Words.userLocal
        strings.userNotActive = Words.userNotActive
        strings.userUnnamed = Words.userUnnamed
        strings.userChangePassword = Words.userChangePassword
        strings.userChangeUsername = Words.userChangeUsername
        strings.userNewPassword = Words.userNewPassword
        strings.userNewUsername = Words.userNewUsername
        strings.userChange = Words.userChange
        strings.userPasswordChanged = Words.userPasswordChanged
        strings.userUsernameChanged = Words.userUsernameChanged
        strings.userChangeUsernameFailed = Words.userChangeUsernameFailed
        strings.userDelete = Words.userDelete
        strings.userDeleteTitle = { Words.userDeleteTitle($0) }
        strings.userDeleteText = Words.userDeleteText
        strings.userPrivilegesNote = Words.userPrivilegesNote
        strings.userGroup = { value in
            switch value {
            case .admin: Words.UserGroup.admin
            case .users: Words.UserGroup.users
            case .readOnly: Words.UserGroup.readOnly
            case .unknown: ""
            }
        }
        return strings
    }
}
