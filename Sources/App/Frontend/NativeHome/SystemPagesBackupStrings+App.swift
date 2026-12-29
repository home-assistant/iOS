import HADashboardPanelsKit
import HADashboardRuntimeKit
import Shared

private typealias Words = L10n.NativeHome.SystemPages.Backup

extension SystemPagesBackupStrings {
    /// The backups' pages' words in the user's language, from the app's translations.
    static var app: SystemPagesBackupStrings {
        var strings = SystemPagesBackupStrings()
        strings.title = FrontendStrings.uiPanelConfigBackupCaption
        strings.backupNow = FrontendStrings.uiPanelConfigBackupOverviewNewBackup
        strings.newAutomatic = FrontendStrings.uiPanelConfigBackupOverviewSettingsTitle
        strings.newAutomaticDescription = FrontendStrings.uiPanelConfigBackupDialogsNewAutomaticDescription
        strings.newManual = FrontendStrings.uiPanelConfigBackupDialogsNewManualTitle
        strings.newManualDescription = FrontendStrings.uiPanelConfigBackupDialogsNewManualDescription
        strings.createFailed = FrontendStrings.uiPanelConfigBackupOverviewCreateBackupFailed
        strings.summarySuccess = FrontendStrings.uiPanelConfigBackupOverviewSummaryBackupSuccessHeading
        strings.summaryLastSuccessful = { time, count in
            FrontendStrings.format(
                FrontendStrings.uiPanelConfigBackupOverviewSummaryLastSuccessfulBackupDescription,
                ["relative_time": time, "count": count]
            )
        }
        strings.summaryFailed = FrontendStrings.uiPanelConfigBackupOverviewSummaryLastBackupFailedHeading
        strings.summaryFailedDescription = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigBackupOverviewSummaryLastBackupFailedDescription,
            ["relative_time": $0]
        ) }
        strings.summaryNoBackup = FrontendStrings.uiPanelConfigBackupOverviewSummaryNoBackupHeading
        strings.summaryNoBackupDescription = FrontendStrings.uiPanelConfigBackupOverviewSummaryNoBackupDescription
        strings.summaryNoAutomatic = FrontendStrings.uiPanelConfigBackupOverviewSummaryNoAutomaticBackup
        strings.summaryNext = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigBackupOverviewSummaryNextAutomaticBackup,
            ["day": $0, "time": $1]
        ) }
        strings.today = FrontendStrings.uiPanelConfigBackupOverviewSummaryToday
        strings.tomorrow = FrontendStrings.uiPanelConfigBackupOverviewSummaryTomorrow
        strings.progressCreating = FrontendStrings.uiPanelConfigBackupOverviewProgressHeadingCreateBackup
        strings.progressRestoring = FrontendStrings.uiPanelConfigBackupDialogsRestoreProgressRestoring
        strings.progressReceiving = FrontendStrings.uiPanelConfigBackupOverviewProgressHeadingReceiveBackup
        strings.myBackups = FrontendStrings.uiPanelConfigBackupOverviewBackupsTitle
        strings.countAutomatic = {
            FrontendStrings.format(FrontendStrings.uiPanelConfigBackupOverviewBackupsAutomatic, ["count": $0])
        }
        strings.countManual = {
            FrontendStrings.format(FrontendStrings.uiPanelConfigBackupOverviewBackupsManual, ["count": $0])
        }
        strings.countAppUpdate = {
            FrontendStrings.format(FrontendStrings.uiPanelConfigBackupOverviewBackupsAppUpdate, ["count": $0])
        }
        strings.totalSize = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigBackupOverviewBackupsTotalSize,
            ["size": $0]
        ) }
        strings.showAll = FrontendStrings.uiPanelConfigBackupOverviewBackupsShowAll
        strings.automaticBackup = FrontendStrings.uiPanelConfigBackupOverviewSettingsTitle
        strings.configure = FrontendStrings.uiPanelConfigBackupOverviewSettingsConfigure
        strings.settingsSchedule = FrontendStrings.uiPanelConfigBackupOverviewSettingsSchedule
        strings.scheduleNever = FrontendStrings.uiPanelConfigBackupOverviewSettingsScheduleNever
        strings.scheduleDaily = { $0.map { FrontendStrings.format(
            FrontendStrings.uiPanelConfigBackupOverviewSettingsScheduleDaily,
            ["time": $0]
        ) } ?? FrontendStrings.uiPanelConfigBackupOverviewSettingsScheduleOptimizedDaily }
        strings.scheduleDays = { days, time in
            time.map { FrontendStrings.format(
                FrontendStrings.uiPanelConfigBackupOverviewSettingsScheduleDays,
                ["days": days, "time": $0]
            ) } ?? FrontendStrings.format(
                FrontendStrings.uiPanelConfigBackupOverviewSettingsScheduleOptimizedDays,
                ["days": days]
            )
        }
        strings.keepAll = FrontendStrings.uiPanelConfigBackupOverviewSettingsScheduleCopiesAll
        strings.keepBackups = {
            FrontendStrings.format(
                FrontendStrings.uiPanelConfigBackupOverviewSettingsScheduleCopiesBackups,
                ["count": $0]
            )
        }
        strings.keepDays = {
            FrontendStrings.format(
                FrontendStrings.uiPanelConfigBackupOverviewSettingsScheduleCopiesDays,
                ["count": $0]
            )
        }
        strings.settingsData = FrontendStrings.uiPanelConfigBackupOverviewSettingsData
        strings.dataSettingsHistory = FrontendStrings.uiPanelConfigBackupOverviewSettingsDataSettingsHistory
        strings.dataSettingsOnly = FrontendStrings.uiPanelConfigBackupOverviewSettingsDataSettingsOnly
        strings.settingsLocations = FrontendStrings.uiPanelConfigBackupOverviewSettingsLocations
        strings.locationsOne = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigBackupOverviewSettingsLocationsOne,
            ["name": $0]
        ) }
        strings.locationsMany = {
            FrontendStrings.format(FrontendStrings.uiPanelConfigBackupOverviewSettingsLocationsMany, ["count": $0])
        }
        strings.locationsLocalOnly = FrontendStrings.uiPanelConfigBackupOverviewSettingsLocationsLocalOnly
        strings.locationsNone = FrontendStrings.uiPanelConfigBackupOverviewSettingsLocationsNone
        strings.shortWeekdays = [
            "mon": FrontendStrings.uiPanelConfigBackupOverviewSettingsShortWeekdaysMon,
            "tue": FrontendStrings.uiPanelConfigBackupOverviewSettingsShortWeekdaysTue,
            "wed": FrontendStrings.uiPanelConfigBackupOverviewSettingsShortWeekdaysWed,
            "thu": FrontendStrings.uiPanelConfigBackupOverviewSettingsShortWeekdaysThu,
            "fri": FrontendStrings.uiPanelConfigBackupOverviewSettingsShortWeekdaysFri,
            "sat": FrontendStrings.uiPanelConfigBackupOverviewSettingsShortWeekdaysSat,
            "sun": FrontendStrings.uiPanelConfigBackupOverviewSettingsShortWeekdaysSun,
        ]
        strings.noBackups = FrontendStrings.uiPanelConfigBackupNoBackups
        strings.type = FrontendStrings.uiPanelConfigBackupBackupType
        strings.typeAutomatic = FrontendStrings.uiPanelConfigBackupTypeAutomatic
        strings.typeManual = FrontendStrings.uiPanelConfigBackupTypeManual
        strings.typeAppUpdate = FrontendStrings.uiPanelConfigBackupTypeAppUpdate
        strings.typeAll = FrontendStrings.uiPanelConfigBackupDataAppsAll
        strings.backup = FrontendStrings.uiPanelConfigBackupDetailsSummaryTitle
        strings.notFound = FrontendStrings.uiPanelConfigBackupLocationNotFound
        strings.notFoundDescription = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigBackupDetailsNotFoundDescription,
            ["backupId": $0]
        ) }
        strings.detailsError = FrontendStrings.uiPanelConfigBackupDetailsError
        strings.size = FrontendStrings.uiPanelConfigBackupDetailsSummarySize
        strings.created = FrontendStrings.uiPanelConfigBackupDetailsSummaryCreated
        strings.summaryError = FrontendStrings.uiPanelConfigBackupDetailsSummaryErrorTitle
        strings.failedLocations = FrontendStrings.uiPanelConfigBackupDetailsSummaryErrorFailedLocations
        strings.failedApps = FrontendStrings.uiPanelConfigBackupDetailsSummaryErrorFailedApps
        strings.failedFolders = FrontendStrings.uiPanelConfigBackupDetailsSummaryErrorFailedFolders
        strings.restoreTitle = FrontendStrings.uiPanelConfigBackupDetailsRestoreTitle
        strings.restore = FrontendStrings.uiPanelConfigBackupDialogsRestoreActionsRestore
        strings.locations = FrontendStrings.uiPanelConfigBackupDialogsGenerateSyncLocations
        strings.locationFailed = FrontendStrings.uiPanelConfigBackupDetailsLocationsBackupFailed
        strings.unencrypted = FrontendStrings.uiPanelConfigBackupDetailsLocationsUnencrypted
        strings.encrypted = FrontendStrings.uiPanelConfigBackupDetailsLocationsEncrypted
        strings.downloadFromLocation = FrontendStrings.uiPanelConfigBackupDetailsLocationsDownload
        strings.download = FrontendStrings.uiCommonDownload
        strings.delete = FrontendStrings.uiCommonDelete
        strings.thisSystem = FrontendStrings.uiPanelConfigBackupAgentsLocalAgent
        strings.pickerSettings = FrontendStrings.uiPanelConfigBackupDataPickerSettings
        strings.pickerSettingsAndHistory = FrontendStrings.uiPanelConfigBackupOverviewSettingsDataSettingsHistory
        strings.media = FrontendStrings.uiPanelConfigBackupOverviewProgressSegmentsMedia
        strings.shareFolder = FrontendStrings.uiPanelConfigBackupDataShareFolder
        strings.localApps = FrontendStrings.uiPanelConfigBackupDataLocalApps
        strings.ssl = FrontendStrings.uiPanelConfigBackupDataPickerSsl
        strings.apps = FrontendStrings.uiPanelConfigBackupOverviewProgressSegmentsApps
        strings.deleteTitle = FrontendStrings.uiPanelConfigBackupDialogsDeleteTitle
        strings.deleteText = FrontendStrings.uiPanelConfigBackupDialogsDeleteText
        strings.deleteFailed = FrontendStrings.uiPanelConfigBackupDialogsDeleteFailed
        strings.restoreDialogTitle = FrontendStrings.uiPanelConfigBackupDialogsRestoreTitle
        strings.restoreConfirm = FrontendStrings.uiPanelConfigBackupDialogsRestoreConfirmDescription
        strings.restoreFailed = FrontendStrings.uiPanelConfigBackupDialogsRestoreRestoreFailed
        strings.restoreDifferentKey = FrontendStrings.uiPanelConfigBackupDialogsRestoreEncryptionDifferentKey
        strings.restoreIncorrectKey = FrontendStrings.uiPanelConfigBackupDialogsRestoreEncryptionIncorrectKey
        strings.restoreKeyDescription = FrontendStrings.uiPanelConfigBackupDialogsRestoreEncryptionDescription
        strings.restoreKeyWarning = FrontendStrings.uiPanelConfigBackupDialogsRestoreEncryptionWarning
        strings.encryptionKey = FrontendStrings.uiPanelConfigBackupDialogsDownloadEncryptionKey
        strings.restoreRestarting = FrontendStrings.uiPanelConfigBackupDialogsRestoreProgressRestarting
        strings.restoreRestoring = FrontendStrings.uiPanelConfigBackupOverviewProgressHeadingRestoreBackup
        strings.restoreStages = [
            "addon_repositories": FrontendStrings
                .uiPanelConfigBackupOverviewProgressDescriptionRestoreBackupAppRepositories,
            "app_repositories": FrontendStrings
                .uiPanelConfigBackupOverviewProgressDescriptionRestoreBackupAppRepositories,
            "addons": FrontendStrings.uiPanelConfigBackupOverviewProgressDescriptionRestoreBackupApps,
            "apps": FrontendStrings.uiPanelConfigBackupOverviewProgressDescriptionRestoreBackupApps,
            "await_addon_restarts": FrontendStrings
                .uiPanelConfigBackupOverviewProgressDescriptionRestoreBackupAwaitAppRestarts,
            "await_app_restarts": FrontendStrings
                .uiPanelConfigBackupOverviewProgressDescriptionRestoreBackupAwaitAppRestarts,
            "await_home_assistant_restart": FrontendStrings
                .uiPanelConfigBackupOverviewProgressDescriptionRestoreBackupAwaitHomeAssistantRestart,
            "check_home_assistant": FrontendStrings
                .uiPanelConfigBackupOverviewProgressDescriptionRestoreBackupCheckHomeAssistant,
            "docker_config": FrontendStrings.uiPanelConfigBackupOverviewProgressDescriptionRestoreBackupDockerConfig,
            "download_from_agent": FrontendStrings
                .uiPanelConfigBackupOverviewProgressDescriptionRestoreBackupDownloadFromAgent,
            "folders": FrontendStrings.uiPanelConfigBackupOverviewProgressDescriptionRestoreBackupFolders,
            "home_assistant": FrontendStrings.uiPanelConfigBackupOverviewProgressDescriptionRestoreBackupHomeAssistant,
            "remove_delta_addons": FrontendStrings
                .uiPanelConfigBackupOverviewProgressDescriptionRestoreBackupRemoveDeltaApps,
            "remove_delta_apps": FrontendStrings
                .uiPanelConfigBackupOverviewProgressDescriptionRestoreBackupRemoveDeltaApps,
        ]
        strings.downloadTitle = FrontendStrings.uiPanelConfigBackupDialogsDownloadTitle
        strings.downloadDescription = FrontendStrings.uiPanelConfigBackupDialogsDownloadDescription
        strings.downloadEncryptedNote = FrontendStrings.format(
            FrontendStrings.uiPanelConfigBackupDialogsDownloadDownloadBackupEncrypted,
            ["download_it_encrypted": FrontendStrings.uiPanelConfigBackupDialogsDownloadDownloadItEncrypted]
        )
        strings.downloadEncrypted = FrontendStrings.uiPanelConfigBackupDialogsDownloadDownloadItEncrypted
        strings.incorrectKey = FrontendStrings.uiPanelConfigBackupDialogsDownloadIncorrectEncryptionKey
        strings.decryptionNotSupported = FrontendStrings.uiPanelConfigBackupDialogsDownloadDecryptionNotSupported
        strings.decryptionUnsupportedTitle = FrontendStrings
            .uiPanelConfigBackupDialogsDownloadDecryptionUnsupportedTitle
        strings.decryptionUnsupported = FrontendStrings.uiPanelConfigBackupDialogsDownloadDecryptionUnsupported
        strings.checkErrorTitle = FrontendStrings.uiPanelConfigBackupDialogsDownloadErrorCheckTitle
        strings.checkErrorDescription = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigBackupDialogsDownloadErrorCheckDescription,
            ["error": $0]
        ) }
        strings.backupData = FrontendStrings.uiPanelConfigBackupDialogsGenerateDataTitle
        strings.synchronization = FrontendStrings.uiPanelConfigBackupDialogsGenerateSyncTitle
        strings.backupName = FrontendStrings.uiPanelConfigBackupDialogsGenerateSyncName
        strings.locationsDescription = FrontendStrings.uiPanelConfigBackupDialogsGenerateSyncLocationsDescription
        strings.locationsAll = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigBackupDialogsGenerateSyncLocationsOptionsAll,
            ["count": $0]
        ) }
        strings.custom = FrontendStrings.uiPanelConfigBackupDialogsGenerateSyncLocationsOptionsCustom
        strings.cloudAlertTitle = FrontendStrings.uiPanelConfigBackupDialogsGenerateSyncHaCloudAlertTitle
        strings.cloudAlertDescription = FrontendStrings.uiPanelConfigBackupDialogsGenerateSyncHaCloudAlertDescription
        strings.createBackup = FrontendStrings.uiPanelConfigBackupCreateBackup
        strings.next = FrontendStrings.uiCommonNext
        strings.dataSettings = FrontendStrings.uiPanelConfigBackupDataHaSettings
        strings.dataSettingsDescription = FrontendStrings.uiPanelConfigBackupDataHaSettingsDescription
        strings.dataSettingsIncludedDescription = FrontendStrings.uiPanelConfigBackupDataHaSettingsIncludedDescription
        strings.dataHistory = FrontendStrings.uiPanelConfigBackupDataHistory
        strings.dataHistoryDescription = FrontendStrings.uiPanelConfigBackupDataHistoryDescription
        strings.dataMediaDescription = FrontendStrings.uiPanelConfigBackupDataMediaDescription
        strings.dataShareDescription = FrontendStrings.uiPanelConfigBackupDataShareFolderDesc
        strings.dataLocalAppsDescription = FrontendStrings.uiPanelConfigBackupDataLocalAppsDescription
        strings.dataAppsDescription = FrontendStrings.uiPanelConfigBackupDataAppsDescription
        strings.appsAll = FrontendStrings.uiPanelConfigBackupDataAppsAll
        strings.appsNone = FrontendStrings.uiPanelConfigBackupDataAppsNone
        strings.settingsTitle = FrontendStrings.uiPanelConfigBackupDialogsOnboardingScheduleTitle
        strings.cycleTitle = FrontendStrings.uiPanelConfigBackupSettingsScheduleTitle
        strings.cycleDescription = FrontendStrings.uiPanelConfigBackupDialogsOnboardingScheduleDescription
        strings.schedule = FrontendStrings.uiPanelConfigBackupScheduleSchedule
        strings.scheduleDescription = FrontendStrings.uiPanelConfigBackupScheduleScheduleDescription
        strings.optionNever = FrontendStrings.uiPanelConfigBackupScheduleScheduleOptionsNever
        strings.optionDaily = FrontendStrings.uiPanelConfigBackupOverviewSettingsScheduleOptimizedDaily
        strings.optionCustomDays = FrontendStrings.uiPanelConfigBackupScheduleScheduleOptionsCustomDays
        strings.backupEvery = FrontendStrings.uiPanelConfigBackupScheduleBackupEvery
        strings.time = FrontendStrings.uiPanelConfigBackupScheduleTime
        strings.timeDescription = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigBackupScheduleScheduleTimeDescription,
            ["time_range_start": $0, "time_range_end": $1]
        ) }
        strings.timeDefault = FrontendStrings.uiPanelConfigBackupScheduleTimeOptionsDefault
        strings.customTimeLabel = FrontendStrings.uiPanelConfigBackupScheduleCustomTimeLabel
        strings.retention = FrontendStrings.uiPanelConfigBackupScheduleRetention
        strings.retentionDescription = FrontendStrings.uiPanelConfigBackupScheduleRetentionDescription
        strings.retentionThree = FrontendStrings.uiPanelConfigBackupScheduleRetentionPresetsCopies3
        strings.retentionForever = FrontendStrings.uiPanelConfigBackupScheduleRetentionPresetsForever
        strings.keepOnly = FrontendStrings.uiPanelConfigBackupScheduleCustomRetentionLabel
        strings.unitBackups = FrontendStrings.uiPanelConfigBackupScheduleRetentionUnitsCopies
        strings.unitDays = FrontendStrings.uiPanelConfigBackupScheduleRetentionUnitsDays
        strings.settingsLocationsDescription = FrontendStrings.uiPanelConfigBackupSettingsLocationsDescription
        strings.noLocation = FrontendStrings.uiPanelConfigBackupSettingsLocationsNoLocation
        strings.noLocationDescription = FrontendStrings.uiPanelConfigBackupSettingsLocationsNoLocationDescription
        strings.encryptionTurnedOff = FrontendStrings.uiPanelConfigBackupDetailsLocationsEncryptionTurnedOff
        strings.networkStorage = FrontendStrings.uiPanelConfigBackupAgentsNetworkMountAgentDescription
        strings.encryptionKeyDescription = FrontendStrings.uiPanelConfigBackupSettingsEncryptionKeyDescription
        strings.showKey = FrontendStrings.uiPanelConfigBackupEncryptionKeyShowEncryptionKey
        strings.showKeyDescription = FrontendStrings.uiPanelConfigBackupEncryptionKeyShowEncryptionKeyDescription
        strings.show = FrontendStrings.uiPanelConfigBackupEncryptionKeyShowEncryptionKeyAction
        strings.copy = FrontendStrings.uiCommonCopy
        strings.menu = FrontendStrings.uiCommonMenu
        strings.back = FrontendStrings.uiCommonBack
        strings.hide = FrontendStrings.uiCommonHide
        strings.locationTitle = FrontendStrings.uiPanelConfigBackupLocationHeader
        strings.locationNotFound = FrontendStrings.uiPanelConfigBackupLocationNotFound
        strings.locationNotFoundDescription = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigBackupLocationNotFoundDescription,
            ["backupId": $0]
        ) }
        strings.locationConfiguration = FrontendStrings.uiPanelConfigBackupLocationConfigurationTitle
        strings.locationCloudDescription = FrontendStrings.uiPanelConfigBackupLocationConfigurationCloudDescription
        strings.locationEncryption = FrontendStrings.uiPanelConfigBackupLocationEncryptionTitle
        strings.locationEncryptionDescription = FrontendStrings.uiPanelConfigBackupLocationEncryptionDescription
        strings.locationEncrypted = FrontendStrings.uiPanelConfigBackupLocationEncryptionLocationEncrypted
        strings.locationUnencrypted = FrontendStrings.uiPanelConfigBackupLocationEncryptionLocationUnencrypted
        strings.locationEncryptedDescription = FrontendStrings
            .uiPanelConfigBackupLocationEncryptionLocationEncryptedDescription
        strings.locationEncryptedCloudDescription = FrontendStrings
            .uiPanelConfigBackupLocationEncryptionLocationEncryptedCloudDescription
        strings.locationUnencryptedDescription = FrontendStrings
            .uiPanelConfigBackupLocationEncryptionLocationUnencryptedDescription
        strings.encryptionTurnOn = FrontendStrings.uiPanelConfigBackupLocationEncryptionEncryptionTurnOn
        strings.encryptionTurnOff = FrontendStrings.uiPanelConfigBackupLocationEncryptionEncryptionTurnOff
        strings.encryptionTurnOffTitle = FrontendStrings
            .uiPanelConfigBackupLocationEncryptionEncryptionTurnOffConfirmTitle
        strings.encryptionTurnOffText = FrontendStrings
            .uiPanelConfigBackupLocationEncryptionEncryptionTurnOffConfirmText
        strings.encryptionTurnOffAction = FrontendStrings
            .uiPanelConfigBackupLocationEncryptionEncryptionTurnOffConfirmAction
        strings.locationSaveError = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigBackupLocationSaveError,
            ["error": $0]
        ) }
        strings.save = FrontendStrings.uiPanelConfigNetworkHttpSave
        strings.setupTitle = FrontendStrings.uiPanelConfigBackupOverviewOnboardingTitle
        strings.setupDescription = FrontendStrings.uiPanelConfigBackupOverviewOnboardingDescription
        strings.setupKeyDescription = FrontendStrings.uiPanelConfigBackupDialogsOnboardingKeyDescription
        strings.setupChoiceTitle = FrontendStrings.uiPanelConfigBackupDialogsOnboardingSetupTitle
        strings.setupRecommended = FrontendStrings.uiPanelConfigBackupDialogsOnboardingSetupRecommendedHeading
        strings.setupRecommendedDescription = FrontendStrings
            .uiPanelConfigBackupDialogsOnboardingSetupRecommendedDescription
        strings.setupCustomDescription = FrontendStrings.uiPanelConfigBackupDialogsOnboardingSetupCustomDescription
        strings.setupDataDescription = FrontendStrings.uiPanelConfigBackupDialogsOnboardingDataDescription
        strings.setupLocationsDescription = FrontendStrings.uiPanelConfigBackupDialogsOnboardingLocationsDescription
        strings.setupSaveAndCreate = FrontendStrings.uiPanelConfigBackupDialogsOnboardingSaveAndCreate
        strings.setupSaveFailed = Words.setupSaveFailed
        strings.upload = FrontendStrings.uiPanelConfigBackupOverviewMenuUploadBackup
        strings.uploadSelect = FrontendStrings.uiPanelConfigBackupDialogsUploadInputLabel
        strings.uploadSupports = FrontendStrings.uiPanelConfigBackupDialogsUploadSupportsTar
        strings.uploadUnsupported = FrontendStrings.uiPanelConfigBackupDialogsUploadUnsupportedTitle
        strings.uploadUnsupportedText = FrontendStrings.uiPanelConfigBackupDialogsUploadUnsupportedText
        strings.agentError = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigBackupOverviewAgentError,
            ["name": $0]
        ) }
        strings.appUpdateBackup = FrontendStrings.uiPanelConfigBackupOverviewAppUpdateBackupTitle
        strings.appUpdateBackupDescription = FrontendStrings.uiPanelConfigBackupOverviewAppUpdateBackupDescription
        strings.appUpdateBackups = FrontendStrings.uiPanelConfigBackupAppUpdateBackupsHeader
        strings.appUpdateBackupsDescription = FrontendStrings.uiPanelConfigBackupSettingsAppUpdateBackupDescription
        strings.appUpdateLocalOnly = FrontendStrings.uiPanelConfigBackupSettingsAppUpdateBackupLocalOnly
        strings.appUpdateRetentionDescription = FrontendStrings
            .uiPanelConfigBackupSettingsAppUpdateBackupRetentionDescription
        strings.updatePreference = FrontendStrings.uiPanelConfigBackupScheduleUpdatePreferenceLabel
        strings.updatePreferenceDescription = FrontendStrings.uiPanelConfigBackupScheduleUpdatePreferenceSupportingText
        strings.updateSkip = FrontendStrings.uiPanelConfigBackupScheduleUpdatePreferenceSkipBackups
        strings.updateBackUp = FrontendStrings.uiPanelConfigBackupScheduleUpdatePreferenceBackupBeforeUpdate
        strings.appUpdateLoadError = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigBackupSettingsAppUpdateBackupErrorLoad,
            ["error": $0]
        ) }
        strings.appUpdateSaveError = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigBackupSettingsAppUpdateBackupErrorSave,
            ["error": $0]
        ) }
        strings.customTimeDescription = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigBackupScheduleCustomTimeDescription,
            ["time": $0]
        ) }
        strings.scheduleTip = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigBackupScheduleTip,
            ["backup_create": $0]
        ) }
        strings.kitDownload = FrontendStrings.uiPanelConfigBackupEncryptionKeyDownloadEmergencyKit
        strings.kitDescription = FrontendStrings.uiPanelConfigBackupEncryptionKeyDownloadEmergencyKitDescription
        strings.kitDownloadOld = FrontendStrings.uiPanelConfigBackupEncryptionKeyDownloadOldEmergencyKit
        strings.changeKey = FrontendStrings.uiPanelConfigBackupDialogsChangeEncryptionKeyActionsChange
        strings.changeKeyDescription = FrontendStrings.uiPanelConfigBackupEncryptionKeyChangeEncryptionKeyDescription
        strings.changeKeyAction = FrontendStrings.uiPanelConfigBackupEncryptionKeyChangeEncryptionKeyAction
        strings.setKey = FrontendStrings.uiPanelConfigBackupDialogsSetEncryptionKeyKeyTitle
        strings.setKeyDescription = FrontendStrings.uiPanelConfigBackupEncryptionKeySetEncryptionKeyDescription
        strings.setKeyAction = FrontendStrings.uiPanelConfigBackupEncryptionKeySetEncryptionKeyAction
        strings.changeKeyCurrentTitle = FrontendStrings.uiPanelConfigBackupDialogsChangeEncryptionKeyCurrentTitle
        strings.changeKeyCurrentDescription = FrontendStrings
            .uiPanelConfigBackupDialogsChangeEncryptionKeyCurrentDescription
        strings.changeKeyNewTitle = FrontendStrings.uiPanelConfigBackupDialogsChangeEncryptionKeyNewTitle
        strings.changeKeyNewDescription = FrontendStrings.uiPanelConfigBackupDialogsChangeEncryptionKeyNewDescription
        strings.changeKeyDoneTitle = FrontendStrings.uiPanelConfigBackupDialogsChangeEncryptionKeyDoneTitle
        strings.setKeyNewDescription = FrontendStrings.uiPanelConfigBackupDialogsSetEncryptionKeyKeyDescription
        strings.setKeyDoneTitle = FrontendStrings.uiPanelConfigBackupDialogsSetEncryptionKeyDoneTitle
        strings.done = FrontendStrings.uiPanelConfigBackupDialogsChangeEncryptionKeyActionsDone
        strings.cloudNote = FrontendStrings.uiPanelConfigBackupAgentsCloudAgentDescription
        strings.cloudNoSubscription = FrontendStrings.uiPanelConfigBackupAgentsCloudAgentNoSubcription
        strings.locationsUnavailable = FrontendStrings.uiPanelConfigBackupAgentsUnavailableAgents
        strings.locationSettings = FrontendStrings.uiPanelConfigBackupAgentsLocationSettings
        strings.locationKeepsAll = FrontendStrings.uiPanelConfigBackupAgentsRetentionAll
        strings.locationRetentionPaused = FrontendStrings.uiPanelConfigBackupAgentsRetentionInactive
        strings.moreLocations = FrontendStrings.uiPanelConfigBackupSettingsLocationsMoreLocations
        strings.manageStorage = FrontendStrings.uiPanelConfigBackupSettingsLocationsManageNetworkStorage
        strings.cloudBackup = Words.cloudBackup
        strings.cloudBackupDescription = FrontendStrings.uiPanelConfigBackupSettingsLocationsHaCloudDescription
        strings.cloudSignIn = FrontendStrings.uiPanelConfigVoiceAssistantsAssistantsCloudSignIn
        strings.cloudTry = FrontendStrings.uiPanelConfigVoiceAssistantsAssistantsCloudTryOneMonth
        strings.changeDefaultLocation = FrontendStrings.uiPanelConfigBackupSettingsMenuChangeDefaultLocation
        strings.defaultLocationTitle = FrontendStrings.uiPanelConfigBackupDialogsLocalBackupLocationTitle
        strings.defaultLocationDescription = FrontendStrings.uiPanelConfigBackupDialogsLocalBackupLocationDescription
        strings.defaultLocationNote = FrontendStrings.uiPanelConfigBackupDialogsLocalBackupLocationNote
        strings.defaultLocation = FrontendStrings
            .uiPanelConfigBackupDialogsLocalBackupLocationOptionsDefaultBackupMountName
        strings.useDataDisk = FrontendStrings.uiComponentsMountPickerUseDatadisk
        strings.mountsFailed = FrontendStrings.uiComponentsMountPickerErrorFetchMounts
        strings.mountsUnsupported = FrontendStrings.uiComponentsMountPickerErrorNoSupervisor
        strings.retentionGlobal = FrontendStrings.uiPanelConfigBackupScheduleRetentionPresetsGlobal
        strings.customRetention = FrontendStrings.uiPanelConfigBackupScheduleCustomRetention
        strings.locationRetentionInactive = FrontendStrings.uiPanelConfigBackupLocationRetentionInactive
        strings.learnMore = FrontendStrings.uiPanelConfigCommonLearnMore
        strings.encryptionTurnedOffWarning = FrontendStrings
            .uiPanelConfigBackupLocationEncryptionWarningEncryptionTurnOffDescription
        strings
            .locationKeepsBackups = {
                FrontendStrings.format(FrontendStrings.uiPanelConfigBackupAgentsRetentionBackups, ["count": $0])
            }
        strings.locationKeepsDays = { $0 == 1 ? Words.LocationKeepsDays.one($0) : Words.LocationKeepsDays.other($0) }
        strings.retentionForThisSystem = FrontendStrings.uiPanelConfigBackupLocationRetentionForThisSystem
        strings.retentionFor = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigBackupLocationRetentionForLocation,
            ["location": $0]
        ) }
        strings.emergencyKit = BackupEmergencyKitWords(
            title: FrontendStrings.uiPanelConfigBackupEmergencyKitFileTitle,
            description: FrontendStrings.uiPanelConfigBackupEmergencyKitFileDescription,
            date: FrontendStrings.uiPanelConfigBackupEmergencyKitFileDate,
            instance: FrontendStrings.uiPanelConfigBackupEmergencyKitFileInstance,
            url: FrontendStrings.uiPanelConfigAppsRepositoriesUrl,
            encryptionKey: FrontendStrings.uiPanelConfigBackupDialogsDownloadEncryptionKey,
            moreInfo: {
                FrontendStrings.format(FrontendStrings.uiPanelConfigBackupEmergencyKitFileMoreInfo, ["link": $0])
            }
        )
        return strings
    }
}
