import HADashboardPanelsKit
import HADashboardRuntimeKit
import Shared

private typealias Words = L10n.NativeHome.SystemPages.Backup

extension SystemPagesBackupStrings {
    /// The backups' pages' words in the user's language, from the app's translations.
    static var app: SystemPagesBackupStrings {
        var strings = SystemPagesBackupStrings()
        strings.title = Words.title
        strings.backupNow = Words.backupNow
        strings.newAutomatic = Words.newAutomatic
        strings.newAutomaticDescription = Words.newAutomaticDescription
        strings.newManual = Words.newManual
        strings.newManualDescription = Words.newManualDescription
        strings.createFailed = Words.createFailed
        strings.summarySuccess = Words.summarySuccess
        strings.summaryLastSuccessful = { time, count in
            count == 1 ? Words.SummaryLastSuccessful.one(time, count) : Words.SummaryLastSuccessful.other(time, count)
        }
        strings.summaryFailed = Words.summaryFailed
        strings.summaryFailedDescription = { Words.summaryFailedDescription($0) }
        strings.summaryNoBackup = Words.summaryNoBackup
        strings.summaryNoBackupDescription = Words.summaryNoBackupDescription
        strings.summaryNoAutomatic = Words.summaryNoAutomatic
        strings.summaryNext = { Words.summaryNext($0, $1) }
        strings.today = Words.today
        strings.tomorrow = Words.tomorrow
        strings.progressCreating = Words.progressCreating
        strings.progressRestoring = Words.progressRestoring
        strings.progressReceiving = Words.progressReceiving
        strings.myBackups = Words.myBackups
        strings.countAutomatic = {
            $0 == 1 ? Words.CountAutomatic.one($0) : Words.CountAutomatic.other($0)
        }
        strings.countManual = {
            $0 == 1 ? Words.CountManual.one($0) : Words.CountManual.other($0)
        }
        strings.countAppUpdate = {
            $0 == 1 ? Words.CountAppUpdate.one($0) : Words.CountAppUpdate.other($0)
        }
        strings.totalSize = { Words.totalSize($0) }
        strings.showAll = Words.showAll
        strings.automaticBackup = Words.automaticBackup
        strings.configure = Words.configure
        strings.settingsSchedule = Words.settingsSchedule
        strings.scheduleNever = Words.scheduleNever
        strings.scheduleDaily = { $0.map { Words.scheduleDailyAt($0) } ?? Words.scheduleDaily }
        strings.scheduleDays = { days, time in
            time.map { Words.scheduleDaysAt(days, $0) } ?? Words.scheduleDays(days)
        }
        strings.keepAll = Words.keepAll
        strings.keepBackups = {
            $0 == 1 ? Words.KeepBackups.one($0) : Words.KeepBackups.other($0)
        }
        strings.keepDays = {
            $0 == 1 ? Words.KeepDays.one($0) : Words.KeepDays.other($0)
        }
        strings.settingsData = Words.settingsData
        strings.dataSettingsHistory = Words.dataSettingsHistory
        strings.dataSettingsOnly = Words.dataSettingsOnly
        strings.settingsLocations = Words.settingsLocations
        strings.locationsOne = { Words.locationsOne($0) }
        strings.locationsMany = {
            $0 == 1 ? Words.LocationsMany.one($0) : Words.LocationsMany.other($0)
        }
        strings.locationsLocalOnly = Words.locationsLocalOnly
        strings.locationsNone = Words.locationsNone
        strings.shortWeekdays = [
            "mon": Words.ShortWeekdays.mon,
            "tue": Words.ShortWeekdays.tue,
            "wed": Words.ShortWeekdays.wed,
            "thu": Words.ShortWeekdays.thu,
            "fri": Words.ShortWeekdays.fri,
            "sat": Words.ShortWeekdays.sat,
            "sun": Words.ShortWeekdays.sun,
        ]
        strings.noBackups = Words.noBackups
        strings.type = Words.type
        strings.typeAutomatic = Words.typeAutomatic
        strings.typeManual = Words.typeManual
        strings.typeAppUpdate = Words.typeAppUpdate
        strings.typeAll = Words.typeAll
        strings.backup = Words.backup
        strings.notFound = Words.notFound
        strings.notFoundDescription = { Words.notFoundDescription($0) }
        strings.detailsError = Words.detailsError
        strings.size = Words.size
        strings.created = Words.created
        strings.summaryError = Words.summaryError
        strings.failedLocations = Words.failedLocations
        strings.failedApps = Words.failedApps
        strings.failedFolders = Words.failedFolders
        strings.restoreTitle = Words.restoreTitle
        strings.restore = Words.restore
        strings.locations = Words.locations
        strings.locationFailed = Words.locationFailed
        strings.unencrypted = Words.unencrypted
        strings.encrypted = Words.encrypted
        strings.downloadFromLocation = Words.downloadFromLocation
        strings.download = Words.download
        strings.delete = Words.delete
        strings.thisSystem = Words.thisSystem
        strings.pickerSettings = Words.pickerSettings
        strings.pickerSettingsAndHistory = Words.pickerSettingsAndHistory
        strings.media = Words.media
        strings.shareFolder = Words.shareFolder
        strings.localApps = Words.localApps
        strings.ssl = Words.ssl
        strings.apps = Words.apps
        strings.deleteTitle = Words.deleteTitle
        strings.deleteText = Words.deleteText
        strings.deleteFailed = Words.deleteFailed
        strings.restoreDialogTitle = Words.restoreDialogTitle
        strings.restoreConfirm = Words.restoreConfirm
        strings.restoreFailed = Words.restoreFailed
        strings.restoreDifferentKey = Words.restoreDifferentKey
        strings.restoreIncorrectKey = Words.restoreIncorrectKey
        strings.restoreKeyDescription = Words.restoreKeyDescription
        strings.restoreKeyWarning = Words.restoreKeyWarning
        strings.encryptionKey = Words.encryptionKey
        strings.restoreRestarting = Words.restoreRestarting
        strings.restoreRestoring = Words.restoreRestoring
        strings.restoreStages = [
            "addon_repositories": Words.RestoreStages.addonRepositories,
            "app_repositories": Words.RestoreStages.appRepositories,
            "addons": Words.RestoreStages.addons,
            "apps": Words.RestoreStages.apps,
            "await_addon_restarts": Words.RestoreStages.awaitAddonRestarts,
            "await_app_restarts": Words.RestoreStages.awaitAppRestarts,
            "await_home_assistant_restart": Words.RestoreStages.awaitHomeAssistantRestart,
            "check_home_assistant": Words.RestoreStages.checkHomeAssistant,
            "docker_config": Words.RestoreStages.dockerConfig,
            "download_from_agent": Words.RestoreStages.downloadFromAgent,
            "folders": Words.RestoreStages.folders,
            "home_assistant": Words.RestoreStages.homeAssistant,
            "remove_delta_addons": Words.RestoreStages.removeDeltaAddons,
            "remove_delta_apps": Words.RestoreStages.removeDeltaApps,
        ]
        strings.downloadTitle = Words.downloadTitle
        strings.downloadDescription = Words.downloadDescription
        strings.downloadEncryptedNote = Words.downloadEncryptedNote
        strings.downloadEncrypted = Words.downloadEncrypted
        strings.incorrectKey = Words.incorrectKey
        strings.decryptionNotSupported = Words.decryptionNotSupported
        strings.decryptionUnsupportedTitle = Words.decryptionUnsupportedTitle
        strings.decryptionUnsupported = Words.decryptionUnsupported
        strings.checkErrorTitle = Words.checkErrorTitle
        strings.checkErrorDescription = { Words.checkErrorDescription($0) }
        strings.backupData = Words.backupData
        strings.synchronization = Words.synchronization
        strings.backupName = Words.backupName
        strings.locationsDescription = Words.locationsDescription
        strings.locationsAll = { Words.locationsAll($0) }
        strings.custom = Words.custom
        strings.cloudAlertTitle = Words.cloudAlertTitle
        strings.cloudAlertDescription = Words.cloudAlertDescription
        strings.createBackup = Words.createBackup
        strings.next = Words.next
        strings.dataSettings = Words.dataSettings
        strings.dataSettingsDescription = Words.dataSettingsDescription
        strings.dataSettingsIncludedDescription = Words.dataSettingsIncludedDescription
        strings.dataHistory = Words.dataHistory
        strings.dataHistoryDescription = Words.dataHistoryDescription
        strings.dataMediaDescription = Words.dataMediaDescription
        strings.dataShareDescription = Words.dataShareDescription
        strings.dataLocalAppsDescription = Words.dataLocalAppsDescription
        strings.dataAppsDescription = Words.dataAppsDescription
        strings.appsAll = Words.appsAll
        strings.appsNone = Words.appsNone
        strings.settingsTitle = Words.settingsTitle
        strings.cycleTitle = Words.cycleTitle
        strings.cycleDescription = Words.cycleDescription
        strings.schedule = Words.schedule
        strings.scheduleDescription = Words.scheduleDescription
        strings.optionNever = Words.optionNever
        strings.optionDaily = Words.optionDaily
        strings.optionCustomDays = Words.optionCustomDays
        strings.backupEvery = Words.backupEvery
        strings.time = Words.time
        strings.timeDescription = { Words.timeDescription($0, $1) }
        strings.timeDefault = Words.timeDefault
        strings.customTimeLabel = Words.customTimeLabel
        strings.retention = Words.retention
        strings.retentionDescription = Words.retentionDescription
        strings.retentionThree = Words.retentionThree
        strings.retentionForever = Words.retentionForever
        strings.keepOnly = Words.keepOnly
        strings.unitBackups = Words.unitBackups
        strings.unitDays = Words.unitDays
        strings.settingsLocationsDescription = Words.settingsLocationsDescription
        strings.noLocation = Words.noLocation
        strings.noLocationDescription = Words.noLocationDescription
        strings.encryptionTurnedOff = Words.encryptionTurnedOff
        strings.networkStorage = Words.networkStorage
        strings.encryptionKeyDescription = Words.encryptionKeyKitDescription
        strings.showKey = Words.showKey
        strings.showKeyDescription = Words.showKeyDescription
        strings.show = Words.show
        strings.copy = Words.copy
        strings.menu = Words.menu
        strings.back = Words.back
        strings.hide = Words.hide
        strings.locationTitle = Words.locationTitle
        strings.locationNotFound = Words.locationNotFound
        strings.locationNotFoundDescription = { Words.locationNotFoundDescription($0) }
        strings.locationConfiguration = Words.locationConfiguration
        strings.locationCloudDescription = Words.locationCloudDescription
        strings.locationEncryption = Words.locationEncryption
        strings.locationEncryptionDescription = Words.locationEncryptionDescription
        strings.locationEncrypted = Words.locationEncrypted
        strings.locationUnencrypted = Words.locationUnencrypted
        strings.locationEncryptedDescription = Words.locationEncryptedDescription
        strings.locationEncryptedCloudDescription = Words.locationEncryptedCloudDescription
        strings.locationUnencryptedDescription = Words.locationUnencryptedDescription
        strings.encryptionTurnOn = Words.encryptionTurnOn
        strings.encryptionTurnOff = Words.encryptionTurnOff
        strings.encryptionTurnOffTitle = Words.encryptionTurnOffTitle
        strings.encryptionTurnOffText = Words.encryptionTurnOffText
        strings.encryptionTurnOffAction = Words.encryptionTurnOffAction
        strings.locationSaveError = { Words.locationSaveError($0) }
        strings.save = Words.save
        strings.setupTitle = Words.setupTitle
        strings.setupDescription = Words.setupDescription
        strings.setupKeyDescription = Words.setupKeyDescription
        strings.setupChoiceTitle = Words.setupChoiceTitle
        strings.setupRecommended = Words.setupRecommended
        strings.setupRecommendedDescription = Words.setupRecommendedDescription
        strings.setupCustomDescription = Words.setupCustomDescription
        strings.setupDataDescription = Words.setupDataDescription
        strings.setupLocationsDescription = Words.setupLocationsDescription
        strings.setupSaveAndCreate = Words.setupSaveAndCreate
        strings.setupSaveFailed = Words.setupSaveFailed
        strings.upload = Words.upload
        strings.uploadSelect = Words.uploadSelect
        strings.uploadSupports = Words.uploadSupports
        strings.uploadUnsupported = Words.uploadUnsupported
        strings.uploadUnsupportedText = Words.uploadUnsupportedText
        strings.agentError = { Words.agentError($0) }
        strings.appUpdateBackup = Words.appUpdateBackup
        strings.appUpdateBackupDescription = Words.appUpdateBackupDescription
        strings.appUpdateBackups = Words.appUpdateBackups
        strings.appUpdateBackupsDescription = Words.appUpdateBackupsDescription
        strings.appUpdateLocalOnly = Words.appUpdateLocalOnly
        strings.appUpdateRetentionDescription = Words.appUpdateRetentionDescription
        strings.updatePreference = Words.updatePreference
        strings.updatePreferenceDescription = Words.updatePreferenceDescription
        strings.updateSkip = Words.updateSkip
        strings.updateBackUp = Words.updateBackUp
        strings.appUpdateLoadError = { Words.appUpdateLoadError($0) }
        strings.appUpdateSaveError = { Words.appUpdateSaveError($0) }
        strings.customTimeDescription = { Words.customTimeDescription($0) }
        strings.scheduleTip = { Words.scheduleTip($0) }
        strings.kitDownload = Words.kitDownload
        strings.kitDescription = Words.kitDescription
        strings.kitDownloadOld = Words.kitDownloadOld
        strings.changeKey = Words.changeKey
        strings.changeKeyDescription = Words.changeKeyDescription
        strings.changeKeyAction = Words.changeKeyAction
        strings.setKey = Words.setKey
        strings.setKeyDescription = Words.setKeyDescription
        strings.setKeyAction = Words.setKeyAction
        strings.changeKeyCurrentTitle = Words.changeKeyCurrentTitle
        strings.changeKeyCurrentDescription = Words.changeKeyCurrentDescription
        strings.changeKeyNewTitle = Words.changeKeyNewTitle
        strings.changeKeyNewDescription = Words.changeKeyNewDescription
        strings.changeKeyDoneTitle = Words.changeKeyDoneTitle
        strings.setKeyNewDescription = Words.setKeyNewDescription
        strings.setKeyDoneTitle = Words.setKeyDoneTitle
        strings.done = Words.done
        strings.cloudNote = Words.cloudNote
        strings.cloudNoSubscription = Words.cloudNoSubscription
        strings.locationsUnavailable = Words.locationsUnavailable
        strings.locationSettings = Words.locationSettings
        strings.locationKeepsAll = Words.locationKeepsAll
        strings.locationRetentionPaused = Words.locationRetentionPaused
        strings.moreLocations = Words.moreLocations
        strings.manageStorage = Words.manageStorage
        strings.cloudBackup = Words.cloudBackup
        strings.cloudBackupDescription = Words.cloudBackupDescription
        strings.cloudSignIn = Words.cloudSignIn
        strings.cloudTry = Words.cloudTry
        strings.changeDefaultLocation = Words.changeDefaultLocation
        strings.defaultLocationTitle = Words.defaultLocationTitle
        strings.defaultLocationDescription = Words.defaultLocationDescription
        strings.defaultLocationNote = Words.defaultLocationNote
        strings.defaultLocation = Words.defaultLocation
        strings.useDataDisk = Words.useDataDisk
        strings.mountsFailed = Words.mountsFailed
        strings.mountsUnsupported = Words.mountsUnsupported
        strings.retentionGlobal = Words.retentionGlobal
        strings.customRetention = Words.customRetention
        strings.locationRetentionInactive = Words.locationRetentionInactive
        strings.learnMore = Words.learnMore
        strings.encryptionTurnedOffWarning = Words.encryptionTurnedOffWarning
        strings
            .locationKeepsBackups = {
                $0 == 1 ? Words.LocationKeepsBackups.one($0) : Words.LocationKeepsBackups.other($0)
            }
        strings.locationKeepsDays = { $0 == 1 ? Words.LocationKeepsDays.one($0) : Words.LocationKeepsDays.other($0) }
        strings.retentionForThisSystem = Words.retentionForThisSystem
        strings.retentionFor = { Words.retentionFor($0) }
        strings.emergencyKit = BackupEmergencyKitWords(
            title: Words.EmergencyKit.title,
            description: Words.EmergencyKit.description,
            date: Words.EmergencyKit.date,
            instance: Words.EmergencyKit.instance,
            url: Words.EmergencyKit.url,
            encryptionKey: Words.EmergencyKit.encryptionKey,
            moreInfo: { Words.EmergencyKit.moreInfo($0) }
        )
        return strings
    }
}
