import HADashboardPanelsKit
import Shared

private typealias Words = L10n.NativeHome.SystemPages.Core

extension SystemPagesCoreStrings {
    /// The core's settings pages' words in the user's language, from the app's translations.
    static var app: SystemPagesCoreStrings {
        var strings = SystemPagesCoreStrings()
        strings.logsProvider = Words.logsProvider
        strings.logsShowCondensed = Words.logsShowCondensed
        strings.logsDownload = Words.logsDownload
        strings.logsSelectNumberOfLines = Words.logsSelectNumberOfLines
        strings.logsLines = Words.logsLines
        strings.download = Words.download
        strings.logsNoErrors = Words.logsNoErrors
        strings.logsNoIssuesSearch = { Words.logsNoIssuesSearch($0) }
        strings.logsNoIssuesIntegration = { Words.logsNoIssuesIntegration($0) }
        strings.logsNoIssuesFilters = Words.logsNoIssuesFilters
        strings.logsFailedGetLogs = { Words.logsFailedGetLogs($0, $1) }
        strings.logsFileDisabledEnvironment = Words.logsFileDisabledEnvironment
        strings.logsProviderNotFound = Words.logsProviderNotFound
        strings.logsProviderNotAvailable = { Words.logsProviderNotAvailable($0) }
        strings.logsIntegrationWaiting = { Words.logsIntegrationWaiting($0) }
        strings.logsIntegrationUnsupported = Words.logsIntegrationUnsupported
        strings.logsLive = Words.logsLive
        strings.filters = Words.filters
        strings.clearFilters = Words.clearFilters
        strings.edit = Words.edit
        strings.save = Words.save
        strings.generalUpdateUnitsLabel = Words.generalUpdateUnitsLabel
        strings.generalUpdateUnitsText1 = Words.generalUpdateUnitsText1
        strings.generalUpdateUnitsText2 = Words.generalUpdateUnitsText2
        strings.generalUpdateUnitsText3 = Words.generalUpdateUnitsText3
        strings.generalUpdateUnitsConfirmTitle = Words.generalUpdateUnitsConfirmTitle
        strings.generalUpdateUnitsConfirmText = Words.generalUpdateUnitsConfirmText
        strings.generalUpdateUnitsConfirmUpdate = Words.generalUpdateUnitsConfirmUpdate
        strings.generalFindCurrencyValue = Words.generalFindCurrencyValue
        strings.restartHeading = Words.restartHeading
        strings.restartMoreOptions = Words.restartMoreOptions
        strings.restartBackupInProgress = Words.restartBackupInProgress
        strings.restartUploadInProgress = Words.restartUploadInProgress
        strings.restartRestoreInProgress = Words.restartRestoreInProgress
        strings.restartWaitForBackup = Words.restartWaitForBackup
        strings.restartWaitForUpload = Words.restartWaitForUpload
        strings.restartWaitForRestore = Words.restartWaitForRestore
        strings.restartInterruptAutomations = Words.restartInterruptAutomations
        strings.restartNoInterruptAutomations = Words.restartNoInterruptAutomations
        strings.restartReloadTitle = Words.restartReloadTitle
        strings.restartReloadDescription = Words.restartReloadDescription
        strings.restartReloading = Words.restartReloading
        strings.restartReloadFailed = Words.restartReloadFailed
        strings.restartTitle = { action in
            switch action {
            case .restart: Words.RestartTitle.restart
            case .reboot: Words.RestartTitle.reboot
            case .shutdown: Words.RestartTitle.shutdown
            case .restartSafeMode: Words.RestartTitle.restartSafeMode
            }
        }
        strings.restartDescription = { action in
            switch action {
            case .restart: Words.RestartDescription.restart
            case .reboot: Words.RestartDescription.reboot
            case .shutdown: Words.RestartDescription.shutdown
            case .restartSafeMode: Words.RestartDescription.restartSafeMode
            }
        }
        strings.restartConfirmTitle = { action in
            switch action {
            case .restart: Words.RestartConfirmTitle.restart
            case .reboot: Words.RestartConfirmTitle.reboot
            case .shutdown: Words.RestartConfirmTitle.shutdown
            case .restartSafeMode: Words.RestartConfirmTitle.restartSafeMode
            }
        }
        strings.restartConfirmDescription = { action in
            switch action {
            case .restart: Words.RestartConfirmDescription.restart
            case .reboot: Words.RestartConfirmDescription.reboot
            case .shutdown: Words.RestartConfirmDescription.shutdown
            case .restartSafeMode: Words.RestartConfirmDescription.restartSafeMode
            }
        }
        strings.restartConfirmAction = { action, waits in
            switch action {
            case .restart, .restartSafeMode:
                waits ? Words.RestartConfirmAction.restartWait : Words.RestartConfirmAction.restart
            case .reboot:
                waits ? Words.RestartConfirmAction.rebootWait : Words.RestartConfirmAction.reboot
            case .shutdown:
                waits ? Words.RestartConfirmAction.shutdownWait : Words.RestartConfirmAction.shutdown
            }
        }
        strings.restartFailed = { action in
            switch action {
            case .restart, .restartSafeMode: Words.RestartFailed.restart
            case .reboot: Words.RestartFailed.reboot
            case .shutdown: Words.RestartFailed.shutdown
            }
        }
        strings
            .restartHostActionProgress = {
                $0 == .shutdown ? Words.RestartHostActionProgress.shutdown : Words.RestartHostActionProgress.reboot
            }
        strings.systemInformation = Words.systemInformation
        strings.integrationStartupTime = Words.integrationStartupTime
        strings.unhealthyTitle = Words.unhealthyTitle
        strings.unsupportedTitle = Words.unsupportedTitle
        strings.learnMore = Words.learnMore
        strings.coreStats = Words.coreStats
        strings.supervisorStats = Words.supervisorStats
        strings.cpuUsage = Words.cpuUsage
        strings.ramUsage = Words.ramUsage
        strings.healthManage = Words.healthManage
        strings.healthMoreInfo = Words.healthMoreInfo
        strings.healthCopy = Words.healthCopy
        strings.copiedToClipboard = Words.copiedToClipboard
        strings.labsTitle = Words.labsTitle
        strings.labsCustomIntegration = Words.labsCustomIntegration
        strings.labsIntroTitle = Words.labsIntroTitle
        strings.labsIntroSubtitle = Words.labsIntroSubtitle
        strings.labsIntroDescription = Words.labsIntroDescription
        strings.labsIntroWarning = Words.labsIntroWarning
        strings.labsEmptyTitle = Words.labsEmptyTitle
        strings.labsEmptyDescription = Words.labsEmptyDescription
        strings.labsProvideFeedback = Words.labsProvideFeedback
        strings.labsReportIssue = Words.labsReportIssue
        strings.labsEnable = Words.labsEnable
        strings.labsDisable = Words.labsDisable
        strings.labsEnableTitle = Words.labsEnableTitle
        strings.labsEnableConfirmation = Words.labsEnableConfirmation
        strings.labsDisableTitle = Words.labsDisableTitle
        strings.labsDisableConfirmation = Words.labsDisableConfirmation
        strings.labsEnableFailed = { Words.labsEnableFailed($0) }
        strings.labsDisableFailed = { Words.labsDisableFailed($0) }
        strings.labsCreatingBackup = Words.labsCreatingBackup
        strings.labsBackingUpBeforeEnabling = Words.labsBackingUpBeforeEnabling
        strings.labsBackupAutomatic = Words.labsBackupAutomatic
        strings.labsBackupAutomaticLast = { Words.labsBackupAutomaticLast($0) }
        strings.labsBackupAutomaticNone = Words.labsBackupAutomaticNone
        strings.labsBackupManual = Words.labsBackupManual
        strings.labsBackupManualDescription = Words.labsBackupManualDescription
        strings.aiTitle = Words.aiTitle
        strings.aiTaskHeader = Words.aiTaskHeader
        strings.aiTaskDescription = Words.aiTaskDescription
        strings.aiGenDataHeader = Words.aiGenDataHeader
        strings.aiGenDataDescription = Words.aiGenDataDescription
        strings.aiGenImageHeader = Words.aiGenImageHeader
        strings.aiGenImageDescription = Words.aiGenImageDescription
        strings.aiEvaluateHeader = Words.aiEvaluateHeader
        strings.aiEvaluateDescription = Words.aiEvaluateDescription
        strings.aiNone = Words.aiNone
        strings.entityIdFormatTitle = Words.entityIdFormatTitle
        strings.entityIdFormatHeader = Words.entityIdFormatHeader
        strings.entityIdFormatDescription = Words.entityIdFormatDescription
        strings.entityIdFormatLabel = Words.entityIdFormatLabel
        strings.entityIdFormatAdd = Words.entityIdFormatAdd
        strings.entityIdFormatExamples = Words.entityIdFormatExamples
        strings.entityIdFormatPreviewError = Words.entityIdFormatPreviewError
        strings.entityIdFormatUnusedPart = { Words.entityIdFormatUnusedPart($0) }
        strings.entityIdFormatReset = Words.entityIdFormatReset
        strings.entityIdParts = [
            "floor": Words.EntityIdParts.floor,
            "area": Words.EntityIdParts.area,
            "parent_device": Words.EntityIdParts.parentDevice,
            "device": Words.EntityIdParts.device,
            "entity": Words.EntityIdParts.entity,
        ]
        strings.entityIdExamples = [
            EntityIdExample(name: Words.EntityIdExamples.Thermostat.name, parts: [
                .floor: Words.EntityIdExamples.Thermostat.floor,
                .area: Words.EntityIdExamples.Thermostat.area,
                .device: Words.EntityIdExamples.Thermostat.device,
                .entity: Words.EntityIdExamples.Thermostat.entity,
            ]),
            EntityIdExample(name: Words.EntityIdExamples.PowerStrip.name, parts: [
                .floor: Words.EntityIdExamples.PowerStrip.floor,
                .area: Words.EntityIdExamples.PowerStrip.area,
                .parentDevice: Words.EntityIdExamples.PowerStrip.parentDevice,
                .device: Words.EntityIdExamples.PowerStrip.device,
                .entity: Words.EntityIdExamples.PowerStrip.entity,
            ]),
        ]
        strings.mcpTitle = Words.mcpTitle
        strings.mcpDescription = { Words.mcpDescription($0) }
        strings.mcpDescriptionDisabled = { Words.mcpDescriptionDisabled($0) }
        strings.mcpDocumentation = Words.mcpDocumentation
        strings.mcpEnable = Words.mcpEnable
        strings.mcpDisable = Words.mcpDisable
        strings.mcpDisableTitle = Words.mcpDisableTitle
        strings.mcpDisableText = Words.mcpDisableText
        strings.mcpMainURL = Words.mcpMainUrl
        strings.mcpIndividualURLs = Words.mcpIndividualUrLs
        strings.mcpCopyURL = Words.mcpCopyUrl
        strings.mcpConfigure = Words.mcpConfigure
        strings.mcpLoadError = Words.mcpLoadError
        strings.mcpEnableError = Words.mcpEnableError
        strings.mcpDisableError = Words.mcpDisableError
        strings.mcpEnableEntryError = Words.mcpEnableEntryError
        strings.mcpEnableRestart = Words.mcpEnableRestart
        return strings
    }
}
