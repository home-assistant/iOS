import HADashboardPanelsKit
import Shared

private typealias Words = L10n.NativeHome.SystemPages.Core

extension SystemPagesCoreStrings {
    /// The core's settings pages' words in the user's language, from the app's translations.
    static var app: SystemPagesCoreStrings {
        var strings = SystemPagesCoreStrings()
        strings.logsProvider = FrontendStrings.uiPanelConfigLogsLogProvider
        strings.logsShowCondensed = FrontendStrings.uiPanelConfigLogsShowCondensedLogs
        strings.logsDownload = FrontendStrings.uiPanelConfigLogsDownloadLogs
        strings.logsSelectNumberOfLines = FrontendStrings.uiPanelConfigLogsSelectNumberOfLines
        strings.logsLines = FrontendStrings.uiPanelConfigLogsLines
        strings.download = FrontendStrings.uiCommonDownload
        strings.logsNoErrors = FrontendStrings.uiPanelConfigLogsNoErrors
        strings.logsNoIssuesSearch = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigLogsNoIssuesSearch,
            ["term": $0]
        ) }
        strings.logsNoIssuesIntegration = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigLogsNoIssuesIntegration,
            ["integration": $0]
        ) }
        strings.logsNoIssuesFilters = FrontendStrings.uiPanelConfigLogsNoIssuesFilters
        strings.logsFailedGetLogs = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigLogsFailedGetLogs,
            ["provider": $0, "error": $1]
        ) }
        strings.logsFileDisabledEnvironment = FrontendStrings.uiPanelConfigLogsLogFileDisabledEnvironment
        strings.logsProviderNotFound = FrontendStrings.uiPanelConfigLogsProviderNotFound
        strings.logsProviderNotAvailable = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigLogsProviderNotAvailable,
            ["provider": $0]
        ) }
        strings.logsIntegrationWaiting = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigIntegrationsConfigEntryLiveLogWaiting,
            ["integration": $0]
        ) }
        strings.logsIntegrationUnsupported = FrontendStrings.uiPanelConfigIntegrationsConfigEntryLiveLogUnsupported
        strings.logsLive = FrontendStrings.uiPanelConfigLogsLive
        strings.filters = FrontendStrings.uiComponentsSubpageDataTableFilters
        strings.clearFilters = FrontendStrings.uiComponentsSubpageDataTableClearFilter
        strings.edit = FrontendStrings.uiCommonEdit
        strings.save = FrontendStrings.uiCommonSave
        strings.generalUpdateUnitsLabel = FrontendStrings.uiPanelConfigCoreSectionCoreCoreConfigUpdateUnitsLabel
        strings.generalUpdateUnitsText1 = FrontendStrings.uiPanelConfigCoreSectionCoreCoreConfigUpdateUnitsText1
        strings.generalUpdateUnitsText2 = FrontendStrings.uiPanelConfigCoreSectionCoreCoreConfigUpdateUnitsText2
        strings.generalUpdateUnitsText3 = FrontendStrings.uiPanelConfigCoreSectionCoreCoreConfigUpdateUnitsText3
        strings.generalUpdateUnitsConfirmTitle = FrontendStrings
            .uiPanelConfigCoreSectionCoreCoreConfigUpdateUnitsConfirmTitle
        strings.generalUpdateUnitsConfirmText = FrontendStrings
            .uiPanelConfigCoreSectionCoreCoreConfigUpdateUnitsConfirmText
        strings.generalUpdateUnitsConfirmUpdate = FrontendStrings
            .uiPanelConfigCoreSectionCoreCoreConfigUpdateUnitsConfirmUpdate
        strings.generalFindCurrencyValue = FrontendStrings.uiPanelConfigCoreSectionCoreCoreConfigFindCurrencyValue
        strings.restartHeading = FrontendStrings.uiDialogsRestartHeading
        strings.restartMoreOptions = FrontendStrings.uiDialogsRestartMoreOptions
        strings.restartBackupInProgress = FrontendStrings.uiDialogsRestartBackupInProgress
        strings.restartUploadInProgress = FrontendStrings.uiDialogsRestartUploadInProgress
        strings.restartRestoreInProgress = FrontendStrings.uiDialogsRestartRestoreInProgress
        strings.restartWaitForBackup = FrontendStrings.uiDialogsRestartWaitForBackup
        strings.restartWaitForUpload = FrontendStrings.uiDialogsRestartWaitForUpload
        strings.restartWaitForRestore = FrontendStrings.uiDialogsRestartWaitForRestore
        strings.restartInterruptAutomations = FrontendStrings.uiDialogsRestartInterruptAutomations
        strings.restartNoInterruptAutomations = FrontendStrings.uiDialogsRestartNoInterruptAutomations
        strings.restartReloadTitle = FrontendStrings.uiDialogsRestartReloadTitle
        strings.restartReloadDescription = FrontendStrings.uiDialogsRestartReloadDescription
        strings.restartReloading = FrontendStrings.uiDialogsRestartReloadReloading
        strings.restartReloadFailed = FrontendStrings.uiDialogsRestartReloadFailed
        strings.restartTitle = { action in
            switch action {
            case .restart: FrontendStrings.uiPanelConfigSystemDashboardRestartHomeassistant
            case .reboot: FrontendStrings.uiDialogsRestartRebootTitle
            case .shutdown: FrontendStrings.uiDialogsRestartShutdownTitle
            case .restartSafeMode: FrontendStrings.uiDialogsRestartRestartSafeModeTitle
            }
        }
        strings.restartDescription = { action in
            switch action {
            case .restart: FrontendStrings.uiDialogsRestartRestartDescription
            case .reboot: FrontendStrings.uiDialogsRestartRebootDescription
            case .shutdown: FrontendStrings.uiDialogsRestartShutdownDescription
            case .restartSafeMode: FrontendStrings.uiDialogsRestartRestartSafeModeDescription
            }
        }
        strings.restartConfirmTitle = { action in
            switch action {
            case .restart: FrontendStrings.uiDialogsRestartRestartConfirmTitle
            case .reboot: FrontendStrings.uiDialogsRestartRebootConfirmTitle
            case .shutdown: FrontendStrings.uiDialogsRestartShutdownConfirmTitle
            case .restartSafeMode: FrontendStrings.uiDialogsRestartRestartSafeModeConfirmTitle
            }
        }
        strings.restartConfirmDescription = { action in
            switch action {
            case .restart: FrontendStrings.uiDialogsRestartRestartConfirmDescription
            case .reboot: FrontendStrings.uiDialogsRestartRebootConfirmDescription
            case .shutdown: FrontendStrings.uiDialogsRestartShutdownConfirmDescription
            case .restartSafeMode: FrontendStrings.uiDialogsRestartRestartSafeModeConfirmDescription
            }
        }
        strings.restartConfirmAction = { action, waits in
            switch action {
            case .restart, .restartSafeMode:
                waits ? FrontendStrings.uiDialogsRestartRestartConfirmActionBackup : FrontendStrings
                    .uiDialogsRestartRestartConfirmAction
            case .reboot:
                waits ? FrontendStrings.uiDialogsRestartRebootConfirmActionBackup : FrontendStrings
                    .uiPanelConfigDashboardReboot
            case .shutdown:
                waits ? FrontendStrings.uiDialogsRestartShutdownConfirmActionBackup : FrontendStrings
                    .uiDialogsRestartShutdownConfirmAction
            }
        }
        strings.restartFailed = { action in
            switch action {
            case .restart,
                 .restartSafeMode: FrontendStrings.uiPanelConfigToolsTabsYamlSectionServerManagementRestartError
            case .reboot: FrontendStrings.uiDialogsRestartRebootFailed
            case .shutdown: FrontendStrings.uiDialogsRestartShutdownFailed
            }
        }
        strings
            .restartHostActionProgress = {
                $0 == .shutdown ? FrontendStrings.uiDialogsRestartShutdownActionToast : FrontendStrings
                    .uiDialogsRestartRebootActionToast
            }
        strings.systemInformation = FrontendStrings.uiPanelConfigRepairsSystemInformation
        strings.integrationStartupTime = FrontendStrings.uiPanelConfigRepairsIntegrationStartupTime
        strings.unhealthyTitle = FrontendStrings.uiDialogsUnhealthyTitle
        strings.unsupportedTitle = FrontendStrings.uiDialogsUnsupportedTitle
        strings.learnMore = FrontendStrings.uiPanelConfigCommonLearnMore
        strings.coreStats = FrontendStrings.uiPanelConfigSystemHealthCoreStats
        strings.supervisorStats = FrontendStrings.uiPanelConfigSystemHealthSupervisorStats
        strings.cpuUsage = FrontendStrings.uiPanelConfigSystemHealthCpuUsage
        strings.ramUsage = FrontendStrings.uiPanelConfigSystemHealthRamUsage
        strings.healthManage = FrontendStrings.uiPanelConfigInfoSystemHealthManage
        strings.healthMoreInfo = FrontendStrings.uiPanelConfigInfoSystemHealthMoreInfo
        strings.healthCopy = FrontendStrings.uiPanelConfigRepairsCopy
        strings.copiedToClipboard = FrontendStrings.uiCommonCopiedClipboard
        strings.labsTitle = FrontendStrings.uiPanelConfigLabsCaption
        strings.labsCustomIntegration = FrontendStrings.uiPanelConfigLabsCustomIntegration
        strings.labsIntroTitle = FrontendStrings.uiPanelConfigLabsIntroTitle
        strings.labsIntroSubtitle = FrontendStrings.uiPanelConfigLabsIntroSubtitle
        strings.labsIntroDescription = FrontendStrings.uiPanelConfigLabsIntroDescription
        strings.labsIntroWarning = FrontendStrings.uiPanelConfigLabsIntroWarning
        strings.labsEmptyTitle = FrontendStrings.uiPanelConfigLabsEmptyTitle
        strings.labsEmptyDescription = FrontendStrings.uiPanelConfigLabsEmptyDescription
        strings.labsProvideFeedback = FrontendStrings.uiPanelConfigLabsProvideFeedback
        strings.labsReportIssue = FrontendStrings.uiPanelConfigLabsReportIssue
        strings.labsEnable = FrontendStrings.uiPanelConfigLabsEnable
        strings.labsDisable = FrontendStrings.uiPanelConfigLabsDisable
        strings.labsEnableTitle = FrontendStrings.uiPanelConfigLabsEnableTitle
        strings.labsEnableConfirmation = FrontendStrings.uiPanelConfigLabsEnableConfirmation
        strings.labsDisableTitle = FrontendStrings.uiPanelConfigLabsDisableTitle
        strings.labsDisableConfirmation = FrontendStrings.uiPanelConfigLabsDisableConfirmation
        strings
            .labsEnableFailed = { FrontendStrings.format(FrontendStrings.uiPanelConfigLabsEnableFailed, ["error": $0]) }
        strings.labsDisableFailed = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigLabsDisableFailed,
            ["error": $0]
        ) }
        strings.labsCreatingBackup = FrontendStrings.uiPanelConfigLabsProgressCreatingBackup
        strings.labsBackingUpBeforeEnabling = FrontendStrings.uiPanelConfigLabsProgressBackingUpBeforeEnabling
        strings.labsBackupAutomatic = FrontendStrings.uiPanelConfigLabsCreateBackupAutomatic
        strings.labsBackupAutomaticLast = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigLabsCreateBackupAutomaticDescriptionLast,
            ["relative_time": $0]
        ) }
        strings.labsBackupAutomaticNone = FrontendStrings.uiPanelConfigLabsCreateBackupAutomaticDescriptionNone
        strings.labsBackupManual = FrontendStrings.uiPanelConfigLabsCreateBackupManual
        strings.labsBackupManualDescription = FrontendStrings.uiPanelConfigLabsCreateBackupManualDescription
        strings.aiTitle = FrontendStrings.uiPanelConfigAiCaption
        strings.aiTaskHeader = FrontendStrings.uiPanelConfigAiTaskHeader
        strings.aiTaskDescription = Words.aiTaskDescription
        strings.aiGenDataHeader = FrontendStrings.uiPanelConfigAiTaskGenDataHeader
        strings.aiGenDataDescription = FrontendStrings.uiPanelConfigAiTaskGenDataDescription
        strings.aiGenImageHeader = FrontendStrings.uiPanelConfigAiTaskGenImageHeader
        strings.aiGenImageDescription = FrontendStrings.uiPanelConfigAiTaskGenImageDescription
        strings.aiEvaluateHeader = FrontendStrings.uiPanelConfigAiTaskEvaluateHeader
        strings.aiEvaluateDescription = FrontendStrings.uiPanelConfigAiTaskEvaluateDescription
        strings.aiNone = FrontendStrings.uiPanelConfigBackupDataAppsNone
        strings.entityIdFormatTitle = FrontendStrings.uiPanelConfigEntityIdFormatCaption
        strings.entityIdFormatHeader = FrontendStrings.uiPanelConfigEntityIdFormatCardHeader
        strings.entityIdFormatDescription = FrontendStrings.uiPanelConfigEntityIdFormatCardDescription
        strings.entityIdFormatLabel = FrontendStrings.uiPanelConfigEntityIdFormatCardEditorLabel
        strings.entityIdFormatAdd = FrontendStrings.uiPanelConfigEntityIdFormatCardEditorAdd
        strings.entityIdFormatExamples = FrontendStrings.uiPanelConfigEntityIdFormatCardPreview
        strings.entityIdFormatPreviewError = FrontendStrings.uiPanelConfigEntityIdFormatCardPreviewError
        strings.entityIdFormatUnusedPart = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigEntityIdFormatCardUnusedPart,
            ["name": $0]
        ) }
        strings.entityIdFormatReset = FrontendStrings.uiPanelConfigEntityIdFormatCardReset
        strings.entityIdParts = [
            "floor": FrontendStrings.uiPanelConfigAreasEditorFloor,
            "area": FrontendStrings.uiComponentsRelatedItemsArea,
            "parent_device": FrontendStrings.uiPanelConfigDevicesDataTableParentDevice,
            "device": FrontendStrings.uiComponentsTargetPickerTypeDevice,
            "entity": FrontendStrings.uiPanelConfigToolsTabsStatisticsEntity,
        ]
        strings.entityIdExamples = [
            EntityIdExample(name: FrontendStrings.uiPanelConfigEntityIdFormatCardExamplesThermostatName, parts: [
                .floor: FrontendStrings.uiPanelConfigEntityIdFormatCardExamplesThermostatFloor,
                .area: FrontendStrings.uiPanelConfigEntityIdFormatCardExamplesThermostatArea,
                .device: FrontendStrings.uiPanelConfigEntityIdFormatCardExamplesThermostatDevice,
                .entity: FrontendStrings.uiPanelConfigEntityIdFormatCardExamplesThermostatEntity,
            ]),
            EntityIdExample(name: FrontendStrings.uiPanelConfigEntityIdFormatCardExamplesPowerStripName, parts: [
                .floor: FrontendStrings.uiPanelConfigEntityIdFormatCardExamplesPowerStripFloor,
                .area: FrontendStrings.uiPanelConfigEntityIdFormatCardExamplesPowerStripArea,
                .parentDevice: FrontendStrings.uiPanelConfigEntityIdFormatCardExamplesPowerStripParentDevice,
                .device: FrontendStrings.uiPanelConfigEntityIdFormatCardExamplesPowerStripDevice,
                .entity: FrontendStrings.uiPanelConfigEntityIdFormatCardExamplesPowerStripEntity,
            ]),
        ]
        strings.mcpTitle = FrontendStrings.uiPanelConfigMcpHeader
        strings.mcpDescription = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigMcpDescription,
            ["documentation_link": $0]
        ) }
        strings.mcpDescriptionDisabled = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigMcpDescriptionDisabled,
            ["documentation_link": $0]
        ) }
        strings.mcpDocumentation = FrontendStrings.uiPanelConfigMcpDocumentation
        strings.mcpEnable = FrontendStrings.uiPanelConfigLabsEnable
        strings.mcpDisable = FrontendStrings.uiPanelConfigLabsDisable
        strings.mcpDisableTitle = FrontendStrings.uiPanelConfigMcpDisableConfirmTitle
        strings.mcpDisableText = FrontendStrings.uiPanelConfigMcpDisableConfirmText
        strings.mcpMainURL = FrontendStrings.uiPanelConfigMcpYourApiHeader
        strings.mcpIndividualURLs = FrontendStrings.uiPanelConfigMcpApisHeader
        strings.mcpCopyURL = FrontendStrings.uiPanelConfigMcpCopyUrl
        strings.mcpConfigure = FrontendStrings.uiPanelConfigMcpConfigure
        strings.mcpLoadError = FrontendStrings.uiPanelConfigMcpErrorLoad
        strings.mcpEnableError = FrontendStrings.uiPanelConfigMcpErrorEnable
        strings.mcpDisableError = FrontendStrings.uiPanelConfigMcpErrorDeleteEntry
        strings.mcpEnableEntryError = FrontendStrings.uiPanelConfigIntegrationsConfigEntryDisableError
        strings.mcpEnableRestart = FrontendStrings.uiPanelConfigIntegrationsConfigEntryEnableRestartConfirm
        return strings
    }
}
