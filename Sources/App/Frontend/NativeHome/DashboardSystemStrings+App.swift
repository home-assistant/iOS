import HADashboardPanelsKit
import Shared

extension DashboardSystemStrings {
    /// The system pages' and developer tools' words in the user's language, from the app's
    /// translations.
    static var app: DashboardSystemStrings {
        var strings = DashboardSystemStrings()
        strings.aboutBug = FrontendStrings.uiPanelConfigInfoItemsBug
        strings.aboutChangeLog = FrontendStrings.uiPanelConfigInfoItemsChangeLog
        strings.aboutCompanionApp = FrontendStrings.uiPanelConfigInfoExternalAppVersion
        strings.aboutDevelopedBy = FrontendStrings.uiPanelConfigInfoDevelopedBy
        strings.aboutFeature = FrontendStrings.uiPanelConfigInfoItemsFeature
        strings.aboutFrontend = FrontendStrings.uiPanelConfigInfoFrontendVersionLabel
        strings.aboutHelp = FrontendStrings.uiPanelConfigInfoItemsHelp
        strings.aboutInstallationMethod = FrontendStrings.uiPanelConfigInfoInstallationMethod
        strings.aboutLicense = FrontendStrings.uiPanelConfigInfoLicense
        strings.aboutLicenseLink = FrontendStrings.uiPanelConfigInfoItemsLicense
        strings.aboutMerch = FrontendStrings.uiPanelConfigInfoItemsMerch
        strings.aboutProudPartOf = FrontendStrings.uiPanelConfigInfoProudPartOf
        strings.aboutThanks = FrontendStrings.uiPanelConfigInfoItemsThanks
        strings.aboutTitle = FrontendStrings.uiPanelConfigInfoCaption
        strings.actionsAcceptsTarget = FrontendStrings.uiPanelConfigToolsTabsActionsAcceptsTarget
        strings.actionsAction = FrontendStrings.uiComponentsServicePickerAction
        strings.actionsDescription = FrontendStrings.uiPanelConfigToolsTabsActionsDescription
        strings.actionsInvalidYAML = FrontendStrings.uiPanelConfigToolsTabsActionsErrorsYamlInvalidYaml
        strings.actionsPerform = FrontendStrings.uiPanelConfigToolsTabsActionsCallService
        strings.actionsResponse = FrontendStrings.uiPanelConfigToolsTabsActionsResponse
        strings.aiDescription = FrontendStrings.uiPanelConfigAiDescription
        strings.aiTitle = FrontendStrings.uiPanelConfigAiCaption
        strings.analyticsBase = FrontendStrings.uiPanelConfigAnalyticsPreferencesBaseTitle
        strings.analyticsBaseDescription = FrontendStrings.uiPanelConfigAnalyticsPreferencesBaseDescription
        strings.analyticsDescription = FrontendStrings.uiPanelConfigAnalyticsDescription
        strings.analyticsDiagnostics = FrontendStrings.uiPanelConfigAnalyticsPreferencesDiagnosticsTitle
        strings.analyticsDiagnosticsDescription = FrontendStrings
            .uiPanelConfigAnalyticsPreferencesDiagnosticsDescription
        strings.analyticsHeader = FrontendStrings.uiPanelConfigAnalyticsHeader
        strings.analyticsIntro = FrontendStrings.uiPanelConfigAnalyticsIntro
        strings.analyticsLearnMore = FrontendStrings.uiPanelConfigAnalyticsLearnMore
        strings.analyticsNeedBase = FrontendStrings.uiPanelConfigAnalyticsNeedBaseEnabled
        strings.analyticsStatistics = FrontendStrings.uiPanelConfigAnalyticsPreferencesStatisticsTitle
        strings.analyticsStatisticsDescription = FrontendStrings.uiPanelConfigAnalyticsPreferencesStatisticsDescription
        strings.analyticsTitle = FrontendStrings.uiPanelConfigAnalyticsCaption
        strings.analyticsUsage = FrontendStrings.uiPanelConfigAnalyticsPreferencesUsageTitle
        strings.analyticsUsageDescription = FrontendStrings.uiPanelConfigAnalyticsPreferencesUsageDescription
        strings.assistDescription = FrontendStrings.uiPanelConfigToolsTabsAssistDescription
        strings.assistIntent = L10n.NativeHome.System.assistIntent
        strings.assistNoMatch = FrontendStrings.uiPanelConfigToolsTabsAssistNoMatch
        strings.assistParse = FrontendStrings.uiPanelConfigToolsTabsAssistParseSentences
        strings.assistSentences = FrontendStrings.uiPanelConfigToolsTabsAssistSentences
        strings.assistTitle = FrontendStrings.uiPanelConfigToolsTabsAssistTitle
        strings.backupApps = FrontendStrings.uiPanelConfigBackupDataPickerApps
        strings.backupAutomatic = FrontendStrings.uiPanelConfigBackupDialogsNewAutomaticTitle
        strings.backupAutomaticDescription = FrontendStrings.uiPanelConfigBackupDialogsNewAutomaticDescription
        strings.backupCreated = FrontendStrings.uiPanelConfigBackupDetailsSummaryCreated
        strings.backupDetailsTitle = FrontendStrings.uiPanelConfigBackupDetailsSummaryTitle
        strings.backupEncrypted = FrontendStrings.uiPanelConfigBackupDetailsLocationsEncrypted
        strings.backupFailed = FrontendStrings.uiPanelConfigBackupDetailsLocationsBackupFailed
        strings.backupFailedDescription = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigBackupOverviewSummaryLastBackupFailedDescription,
            ["relative_time": $0]
        ) }
        strings.backupFailedHeading = FrontendStrings.uiPanelConfigBackupOverviewSummaryLastBackupFailedHeading
        strings.backupLastSuccessful = { time, count in
            FrontendStrings.format(
                FrontendStrings.uiPanelConfigBackupOverviewSummaryLastSuccessfulBackupDescription,
                ["relative_time": time, "count": count]
            )
        }
        strings.backupLocalApps = FrontendStrings.uiPanelConfigBackupDataPickerLocalApps
        strings.backupLocations = FrontendStrings.uiPanelConfigBackupDetailsLocationsTitle
        strings.backupManual = FrontendStrings.uiPanelConfigBackupDialogsNewManualTitle
        strings.backupMedia = FrontendStrings.uiPanelConfigBackupDataPickerMedia
        strings.backupMyBackups = FrontendStrings.uiPanelConfigBackupOverviewBackupsTitle
        strings.backupNextAutomatic = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigBackupOverviewSummaryNextAutomaticBackup,
            ["day": $0, "time": $1]
        ) }
        strings.backupNoAutomatic = FrontendStrings.uiPanelConfigBackupOverviewSummaryNoAutomaticBackup
        strings.backupNoBackupDescription = FrontendStrings.uiPanelConfigBackupOverviewSummaryNoBackupDescription
        strings.backupNoBackupHeading = FrontendStrings.uiPanelConfigBackupOverviewSummaryNoBackupHeading
        strings.backupNow = FrontendStrings.uiPanelConfigBackupOverviewNewBackup
        strings.backupSSL = FrontendStrings.uiPanelConfigBackupDataPickerSsl
        strings.backupSettings = FrontendStrings.uiPanelConfigBackupDataPickerSettings
        strings.backupSettingsAndHistory = FrontendStrings.uiPanelConfigBackupDataPickerSettingsAndHistory
        strings.backupShareFolder = FrontendStrings.uiPanelConfigBackupDataPickerShareFolder
        strings.backupSize = FrontendStrings.uiPanelConfigBackupDetailsSummarySize
        strings.backupSuccessHeading = FrontendStrings.uiPanelConfigBackupOverviewSummaryBackupSuccessHeading
        strings.backupThisSystem = FrontendStrings.uiPanelConfigBackupAgentsLocalAgent
        strings.backupToday = FrontendStrings.uiPanelConfigBackupOverviewSummaryToday
        strings.backupTomorrow = FrontendStrings.uiPanelConfigBackupOverviewSummaryTomorrow
        strings.backupType = FrontendStrings.uiPanelConfigBackupBackupType
        strings.backupTypeAutomatic = FrontendStrings.uiPanelConfigBackupTypeAutomatic
        strings.backupTypeManual = FrontendStrings.uiPanelConfigBackupTypeManual
        strings.backupUnencrypted = FrontendStrings.uiPanelConfigBackupDetailsLocationsUnencrypted
        strings.backupsDescription = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigBackupDescription,
            ["relative_time": $0]
        ) }
        strings.backupsDescriptionNoBackup = FrontendStrings.uiPanelConfigBackupDescriptionNoBackup
        strings.backupsTitle = FrontendStrings.uiPanelConfigBackupCaption
        strings.copied = FrontendStrings.uiCommonCopiedClipboard
        strings.dashboardsAdd = FrontendStrings.uiPanelConfigLovelaceDashboardsPickerAddDashboard
        strings.dashboardsAdminOnly = FrontendStrings.uiPanelConfigLovelaceDashboardsPickerHeadersRequireAdmin
        strings.dashboardsBuiltIn = FrontendStrings.uiPanelConfigLovelaceDashboardsPickerTypeBuiltIn
        strings.dashboardsInSidebar = FrontendStrings.uiPanelConfigLovelaceDashboardsPickerHeadersSidebar
        strings.dashboardsPanelTitles = [
            "home": FrontendStrings.panelHome,
            "light": FrontendStrings.uiPanelLovelaceEditorFeaturesTypesAreaControlsControlsOptionsLight,
            "security": FrontendStrings.uiPanelProfileTabsSecurity,
            "climate": FrontendStrings.uiPanelLovelaceStrategyAreasGroupsClimate,
            "energy": FrontendStrings.uiPanelConfigEnergyGridDialogEnergy,
            "maintenance": FrontendStrings.uiPanelLovelaceStrategyHomeSummaryListMaintenance,
        ]
        strings.dashboardsTitle = FrontendStrings.uiPanelConfigLovelaceDashboardsCaption
        strings.dashboardsUserCreated = FrontendStrings.uiPanelConfigLovelaceDashboardsPickerTypeUserCreated
        strings.dashboardsYAML = FrontendStrings.uiPanelConfigToolsTabsStatesYaml
        strings.databaseAnalyzing = FrontendStrings.uiPanelConfigStorageDatabaseAnalyzing
        strings
            .databaseAsOf = { FrontendStrings.format(FrontendStrings.uiPanelConfigStorageDatabaseAsOf, ["time": $0]) }
        strings.databaseCalculate = FrontendStrings.uiPanelConfigStorageDatabaseCalculate
        strings.databaseDescription = FrontendStrings.uiPanelConfigStorageDatabaseDescription
        strings.databaseRecalculate = FrontendStrings.uiPanelConfigStorageDatabaseRecalculate
        strings.databaseSize = FrontendStrings.uiPanelConfigStorageDatabaseColumnsSize
        strings.databaseTitle = FrontendStrings.uiPanelConfigStorageDatabaseTitle
        strings.databaseUnknown = FrontendStrings.uiPanelConfigStorageDatabaseUnknown
        strings.databaseUnusedSpace = FrontendStrings.uiPanelConfigStorageDatabaseUnusedSpace
        strings.databaseWAL = { FrontendStrings.format(FrontendStrings.uiPanelConfigStorageDatabaseWal, ["size": $0]) }
        strings.energyBattery = FrontendStrings.uiPanelConfigEnergyBatteryTitle
        strings.energyDevices = FrontendStrings.uiPanelConfigEnergyDeviceConsumptionTitle
        strings.energyFromGrid = FrontendStrings.uiPanelConfigEnergyGridDialogEnergyFromGrid
        strings.energyGas = FrontendStrings.uiPanelConfigEnergyGasTitle
        strings.energyGasDescription = FrontendStrings.uiPanelConfigEnergyGasSub
        strings.energyGasDevices = FrontendStrings.uiPanelConfigEnergyDeviceConsumptionGasTitle
        strings.energyGrid = FrontendStrings.uiPanelConfigEnergyGridTitle
        strings.energyIntoBattery = FrontendStrings.uiPanelConfigEnergyBatteryDialogEnergyIntoBattery
        strings.energyNewDeviceInfo = FrontendStrings.uiPanelConfigEnergyNewDeviceInfo
        strings.energyOutOfBattery = FrontendStrings.uiPanelConfigEnergyBatteryDialogEnergyOutOfBattery
        strings.energySolar = FrontendStrings.uiPanelConfigEnergySolarTitle
        strings.energySolarDescription = FrontendStrings.uiPanelConfigEnergySolarSub
        strings.energyTitle = FrontendStrings.uiPanelConfigEnergyCaption
        strings.energyToGrid = FrontendStrings.uiPanelConfigEnergyGridDialogEnergyToGrid
        strings.energyWater = FrontendStrings.uiPanelConfigEnergyWaterTitle
        strings.energyWaterDescription = FrontendStrings.uiPanelConfigEnergyWaterSub
        strings.energyWaterDevices = FrontendStrings.uiPanelConfigEnergyDeviceConsumptionWaterTitle
        strings.entityIdFormatDescription = FrontendStrings.uiPanelConfigEntityIdFormatDescription
        strings.entityIdFormatTitle = FrontendStrings.uiPanelConfigEntityIdFormatCaption
        strings.eventsClear = FrontendStrings.uiPanelConfigToolsTabsEventsClearEvents
        strings.eventsData = FrontendStrings.uiPanelConfigToolsTabsEventsData
        strings.eventsDescription = FrontendStrings.uiPanelConfigToolsTabsEventsDescription
        strings.eventsEventFired = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigToolsTabsEventsEventFired,
            ["name": $0, "time": $1]
        ) }
        strings.eventsFire = FrontendStrings.uiPanelConfigToolsTabsEventsFireEvent
        strings.eventsFired = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigToolsTabsEventsNotificationEventFired,
            ["type": $0]
        ) }
        strings.eventsListen = FrontendStrings.uiPanelConfigToolsTabsEventsListenToEvents
        strings.eventsStartListening = FrontendStrings.uiPanelConfigToolsTabsEventsStartListening
        strings.eventsStopListening = FrontendStrings.uiPanelConfigToolsTabsEventsStopListening
        strings.eventsSubscribePrompt = FrontendStrings.uiPanelConfigToolsTabsEventsSubscribePrompt
        strings.eventsSubscribeTo = FrontendStrings.uiPanelConfigToolsTabsEventsSubscribeTo
        strings.eventsType = FrontendStrings.uiPanelConfigToolsTabsEventsType
        strings.failedToLoad = L10n.NativeHome.System.failedToLoad
        strings.generalCountry = FrontendStrings.uiPanelConfigCoreSectionCoreCoreConfigCountry
        strings.generalCurrency = FrontendStrings.uiPanelConfigCoreSectionCoreCoreConfigCurrency
        strings.generalDescription = FrontendStrings.uiPanelConfigCoreDescription
        strings.generalEditLocationDescription = FrontendStrings
            .uiPanelConfigCoreSectionCoreCoreConfigEditLocationDescription
        strings.generalEditRequiresStorage = FrontendStrings.uiPanelConfigCoreSectionCoreCoreConfigEditRequiresStorage
        strings.generalElevation = FrontendStrings.uiPanelConfigCoreSectionCoreCoreConfigElevation
        strings.generalElevationMeters = FrontendStrings.uiPanelConfigCoreSectionCoreCoreConfigElevationMeters
        strings.generalHomeName = FrontendStrings.uiPanelConfigCoreSectionCoreHomeNameCardHeader
        strings.generalLanguage = FrontendStrings.uiPanelConfigCoreSectionCoreCoreConfigLanguage
        strings.generalLatitude = FrontendStrings.uiPanelConfigCoreSectionCoreCoreConfigLatitude
        strings.generalLocation = FrontendStrings.uiPanelConfigCoreSectionCoreLocationCardHeader
        strings.generalLongitude = FrontendStrings.uiPanelConfigCoreSectionCoreCoreConfigLongitude
        strings.generalMetricExample = FrontendStrings.uiPanelConfigCoreSectionCoreCoreConfigMetricExample
        strings.generalName = FrontendStrings.uiPanelConfigCoreSectionCoreCoreConfigLocationName
        strings.generalRegion = FrontendStrings.uiPanelConfigCoreSectionCoreRegionalSettingsCardHeader
        strings.generalSave = FrontendStrings.uiCommonSave
        strings.generalTimeZone = FrontendStrings.uiPanelConfigCoreSectionCoreCoreConfigTimeZone
        strings.generalTitle = FrontendStrings.uiPanelConfigCoreCaption
        strings.generalUSCustomaryExample = FrontendStrings.uiPanelConfigCoreSectionCoreCoreConfigUsCustomaryExample
        strings.generalUnitSystem = FrontendStrings.uiPanelConfigCoreSectionCoreCoreConfigUnitSystem
        strings.generalUnitSystemMetric = FrontendStrings.uiPanelConfigCoreSectionCoreCoreConfigUnitSystemMetric
        strings.generalUnitSystemUSCustomary = FrontendStrings
            .uiPanelConfigCoreSectionCoreCoreConfigUnitSystemUsCustomary
        strings.hardwareAttributes = FrontendStrings.uiPanelConfigHardwareSystemHardwareAttributes
        strings.hardwareDescription = FrontendStrings.uiPanelConfigHardwareDescription
        strings.hardwareDevicePath = FrontendStrings.uiPanelConfigHardwareSystemHardwareDevicePath
        strings.hardwareDocumentation = FrontendStrings.uiPanelConfigHardwareDocumentation
        strings.hardwareDocumentationDescription = FrontendStrings.uiPanelConfigHardwareDocumentationDescription
        strings.hardwareGeneric = FrontendStrings.uiPanelConfigHardwareGenericHardware
        strings.hardwareId = FrontendStrings.uiPanelConfigHardwareSystemHardwareId
        strings.hardwareName = FrontendStrings.uiPanelConfigHardwareSystemHardwareName
        strings.hardwareSearch = FrontendStrings.uiPanelConfigHardwareSystemHardwareSearch
        strings.hardwareSubsystem = FrontendStrings.uiPanelConfigHardwareSystemHardwareSubsystem
        strings.hardwareSystemHardware = FrontendStrings.uiPanelConfigHardwareSystemHardwareTitle
        strings.hardwareTitle = FrontendStrings.uiPanelConfigHardwareCaption
        strings.labsDescription = FrontendStrings.uiPanelConfigLabsDescription
        strings.labsTitle = FrontendStrings.uiPanelConfigLabsCaption
        strings.loading = FrontendStrings.uiCommonLoading
        strings.logsClear = FrontendStrings.uiPanelConfigLogsClear
        strings.logsCopy = FrontendStrings.uiPanelConfigLogsCopy
        strings.logsCustomIntegration = FrontendStrings.uiPanelConfigLogsCustomIntegration
        strings.logsDescription = FrontendStrings.uiPanelConfigLogsDescription
        strings.logsDetails = { FrontendStrings.format(FrontendStrings.uiPanelConfigLogsDetails, ["level": $0]) }
        strings.logsErrorFromCustomIntegration = FrontendStrings.uiPanelConfigLogsErrorFromCustomIntegration
        strings.logsFirstOccurred = FrontendStrings.uiPanelConfigLogsDetailFirstOccurred
        strings.logsIntegration = FrontendStrings.uiComponentsRelatedItemsIntegration
        strings.logsLastLogged = FrontendStrings.uiPanelConfigLogsDetailLastLogged
        strings.logsLevelCritical = FrontendStrings.uiPanelConfigLogsLevelCritical
        strings.logsLevelDebug = FrontendStrings.uiPanelConfigLogsLevelDebug
        strings.logsLevelError = FrontendStrings.uiPanelConfigLogsLevelError
        strings.logsLevelFilter = FrontendStrings.uiPanelConfigLogsLevelFilterCaption
        strings.logsLevelInfo = FrontendStrings.uiPanelConfigLogsLevelInfo
        strings.logsLevelWarning = FrontendStrings.uiPanelConfigLogsLevelWarning
        strings.logsLoadingLog = FrontendStrings.uiPanelConfigLogsLoadingLog
        strings.logsLogger = FrontendStrings.uiPanelConfigLogsDetailLogger
        strings.logsMultipleMessages = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigLogsMultipleMessages,
            ["time": $0, "counter": $1]
        ) }
        strings.logsNoIssues = FrontendStrings.uiPanelConfigLogsNoIssues
        strings.logsOccurrences = { count in
            FrontendStrings.format(FrontendStrings.uiPanelConfigLogsDetailNumberOfOccurrences, ["count": count])
        }
        strings.logsSearch = FrontendStrings.uiPanelConfigLogsSearch
        strings.logsShowRaw = FrontendStrings.uiPanelConfigLogsShowFullLogs
        strings.logsSource = FrontendStrings.uiPanelConfigLogsDetailSource
        strings.logsTitle = FrontendStrings.uiPanelConfigLogsCaption
        strings.networkAdapter = FrontendStrings.uiPanelConfigNetworkNetworkAdapter
        strings.networkAdapterInfo = FrontendStrings.uiPanelConfigNetworkNetworkAdapterInfo
        strings.networkAutoConfigure = FrontendStrings.uiPanelConfigNetworkAdapterAutoConfigure
        strings.networkAutomatic = FrontendStrings.uiPanelConfigUrlInternalUrlAutomatic
        strings.networkDHCP = FrontendStrings.uiPanelConfigNetworkDiscoveryDhcp
        strings.networkDHCPInfo = FrontendStrings.uiPanelConfigNetworkDiscoveryDhcpInfo
        strings.networkDescription = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigNetworkDescription,
            ["state": $0]
        ) }
        strings.networkDetected = FrontendStrings.uiPanelConfigNetworkAdapterDetected
        strings.networkDisabled = FrontendStrings.uiPanelConfigNetworkDisabled
        strings.networkDiscoveryDescription = FrontendStrings.uiPanelConfigNetworkDiscoveryDescription
        strings.networkDiscoveryTitle = FrontendStrings.uiPanelConfigNetworkDiscoveryTitle
        strings.networkEnabled = FrontendStrings.uiPanelConfigNetworkEnabled
        strings.networkExternalURL = FrontendStrings.uiPanelConfigUrlExternalUrlLabel
        strings.networkIPInformation = FrontendStrings.uiPanelConfigNetworkIpInformation
        strings.networkInternalURL = FrontendStrings.uiPanelConfigUrlInternalUrlLabel
        strings.networkSSDP = FrontendStrings.uiPanelConfigNetworkDiscoverySsdp
        strings.networkSSDPInfo = FrontendStrings.uiPanelConfigNetworkDiscoverySsdpInfo
        strings.networkTitle = FrontendStrings.uiPanelConfigNetworkCaption
        strings.networkURLTitle = FrontendStrings.uiPanelConfigUrlCaption
        strings.networkUseCloud = FrontendStrings.uiPanelConfigUrlExternalUseHaCloud
        strings.networkZeroconf = FrontendStrings.uiPanelConfigNetworkDiscoveryZeroconf
        strings.networkZeroconfInfo = FrontendStrings.uiPanelConfigNetworkDiscoveryZeroconfInfo
        strings.refresh = FrontendStrings.uiCommonRefresh
        strings.repairsDescription = FrontendStrings.uiPanelConfigRepairsDescription
        strings.repairsTitle = FrontendStrings.uiPanelConfigRepairsCaption
        strings.restartConfirmAction = FrontendStrings.uiDialogsRestartRestartConfirmAction
        strings.restartConfirmDescription = FrontendStrings.uiDialogsRestartRestartConfirmDescription
        strings.restartConfirmTitle = FrontendStrings.uiDialogsRestartRestartConfirmTitle
        strings.restartDescription = FrontendStrings.uiDialogsRestartRestartDescription
        strings.restartHomeAssistant = FrontendStrings.uiPanelConfigSystemDashboardRestartHomeassistant
        strings.restartQuickReload = FrontendStrings.uiDialogsRestartReloadTitle
        strings.restartQuickReloadDescription = FrontendStrings.uiDialogsRestartReloadDescription
        strings.search = FrontendStrings.uiComponentsDataTableSearch
        strings.statesAttributes = FrontendStrings.uiPanelConfigToolsTabsStatesAttributes
        strings.statesCopyId = L10n.NativeHome.System.statesCopyId
        strings.statesEntity = FrontendStrings.uiPanelConfigToolsTabsStatesEntity
        strings.statesFilter = FrontendStrings.uiPanelConfigToolsTabsYamlSectionReloadingFilter
        strings.statesLastChanged = FrontendStrings.uiDialogsMoreInfoControlLastChanged
        strings.statesLastUpdated = FrontendStrings.uiDialogsMoreInfoControlLastUpdated
        strings.statesMoreInfo = FrontendStrings.uiCommonMoreInfo
        strings.statesNoEntities = FrontendStrings.uiPanelConfigZhaGroupsNoEntities
        strings.statesState = FrontendStrings.uiPanelConfigToolsTabsStatesState
        strings.statisticsId = FrontendStrings.uiPanelConfigToolsTabsStatisticsDataTableStatisticId
        strings.statisticsIssue = FrontendStrings.uiPanelConfigToolsTabsStatisticsIssue
        strings.statisticsIssues = [
            "units_changed": L10n.NativeHome.System.StatisticsIssue.unitsChanged,
            "mean_type_changed": L10n.NativeHome.System.StatisticsIssue.meanTypeChanged,
            "state_class_removed": FrontendStrings.uiPanelConfigToolsTabsStatisticsIssuesStateClassRemoved,
            "entity_not_recorded": FrontendStrings.uiPanelConfigToolsTabsStatisticsIssuesEntityNotRecorded,
            "entity_no_longer_recorded": FrontendStrings.uiPanelConfigToolsTabsStatisticsIssuesEntityNoLongerRecorded,
            "no_state": FrontendStrings.uiPanelConfigToolsTabsStatisticsIssuesNoState,
        ]
        strings.statisticsNoIssue = FrontendStrings.uiPanelConfigToolsTabsStatisticsNoIssue
        strings.statisticsNone = FrontendStrings.uiComponentsStatisticsChartsNoStatisticsFound
        strings.statisticsSource = FrontendStrings.uiPanelConfigToolsTabsStatisticsDataTableSource
        strings.statisticsUnit = FrontendStrings.uiPanelConfigToolsTabsStatisticsDataTableStatisticsUnit
        strings.storageDescription = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigStorageDescription,
            ["percent_used": $0, "free_space": $1]
        ) }
        strings.storageDetailed = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigStorageDetailedDescription,
            ["used": $0, "total": $1]
        ) }
        strings.storageFree = FrontendStrings.uiPanelConfigStorageSegmentsFree
        strings.storageLifetime = FrontendStrings.uiPanelConfigStorageLifetime
        strings.storageLifetimeDescription = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigStorageLifetimeDescription,
            ["lifetime": $0]
        ) }
        strings.storageLifetimeInfo = FrontendStrings.uiPanelConfigStorageLifetimeUsedDescription
        strings.storageTitle = FrontendStrings.uiPanelConfigStorageCaption
        strings.storageUsed = FrontendStrings.uiPanelConfigStorageSegmentsUsed
        strings.storageUsedSpace = FrontendStrings.uiPanelConfigStorageUsedSpace
        strings.summaryRepairs = { count in
            FrontendStrings.format(FrontendStrings.uiPanelConfigRepairsTitle, ["count": count])
        }
        strings.summaryShowAllRepairs = FrontendStrings.uiPanelConfigRepairsMoreRepairs
        strings.summaryShowAllUpdates = FrontendStrings.uiPanelConfigUpdatesMoreUpdates
        strings.summaryUpdates = { count in
            FrontendStrings.format(FrontendStrings.uiPanelConfigUpdatesTitle, ["count": count])
        }
        strings.systemTitle = FrontendStrings.uiPanelConfigDashboardSystemMain
        strings.templateDescription = FrontendStrings.uiPanelConfigToolsTabsTemplatesDescription
        strings.templateEditor = FrontendStrings.uiPanelConfigToolsTabsTemplatesEditor
        strings.templateReset = FrontendStrings.uiPanelConfigToolsTabsTemplatesReset
        strings.templateResult = FrontendStrings.uiPanelConfigToolsTabsTemplatesResult
        strings.templateResultPlaceholder = FrontendStrings.uiPanelConfigToolsTabsTemplatesResultPlaceholder
        strings.templateResultType = FrontendStrings.uiPanelConfigToolsTabsTemplatesResultType
        strings.toolsActionHistory = FrontendStrings.uiPanelConfigToolsTabsActionHistoryTitle
        strings.toolsActions = FrontendStrings.uiPanelConfigToolsTabsActionsTitle
        strings.toolsAssist = FrontendStrings.uiPanelConfigToolsTabsAssistTab
        strings.toolsDebugConsole = FrontendStrings.uiPanelConfigToolsTabsDebugConsoleTitle
        strings.toolsEvents = FrontendStrings.uiPanelConfigToolsTabsEventsTitle
        strings.toolsStates = FrontendStrings.uiPanelConfigToolsTabsStatesTitle
        strings.toolsStatistics = FrontendStrings.uiPanelConfigToolsTabsStatisticsTitle
        strings.toolsTemplate = FrontendStrings.uiPanelConfigToolsTabsTemplatesTitle
        strings.toolsTitle = FrontendStrings.uiPanelConfigDashboardToolsMain
        strings.toolsYAML = FrontendStrings.uiPanelConfigToolsTabsYamlTitle
        strings.updatesDescription = FrontendStrings.uiPanelConfigUpdatesDescription
        strings.updatesTitle = FrontendStrings.uiPanelConfigUpdatesCaption
        strings.voiceAddAssistant = FrontendStrings.uiPanelConfigVoiceAssistantsAssistantsPipelineAddAssistant
        strings.voiceAssistants = FrontendStrings.uiPanelConfigVoiceAssistantsAssistantsCaption
        strings.voiceConversationAgent = FrontendStrings
            .uiPanelConfigVoiceAssistantsAssistantsPipelineDetailFormConversationEngine
        strings.voiceConversationDescription = FrontendStrings
            .uiPanelConfigVoiceAssistantsAssistantsPipelineDetailStepsConversationDescription
        strings.voiceExpose = FrontendStrings.uiPanelConfigVoiceAssistantsExposeCaption
        strings.voiceExposedEntities = { count in
            FrontendStrings.format(FrontendStrings.uiPanelConfigCloudAccountGoogleExposedEntities, ["number": count])
        }
        strings.voiceLanguage = FrontendStrings.uiPanelConfigVoiceAssistantsAssistantsPipelineDetailFormLanguage
        strings.voiceName = FrontendStrings.uiPanelConfigVoiceAssistantsExposeHeadersName
        strings.voicePreferred = L10n.NativeHome.System.voicePreferred
        strings.voiceSpeechToText = FrontendStrings.uiPanelConfigVoiceAssistantsAssistantsPipelineDetailFormSttEngine
        strings.voiceTextToSpeech = FrontendStrings.uiPanelConfigVoiceAssistantsAssistantsPipelineDetailFormTtsEngine
        strings.voiceTitle = FrontendStrings.uiPanelConfigDashboardVoiceAssistantsMain
        strings.voiceWakeWord = FrontendStrings.uiPanelConfigVoiceAssistantsAssistantsPipelineDetailFormWakeWordEntity
        strings.yamlCheckConfig = FrontendStrings.uiPanelConfigToolsTabsYamlSectionValidationCheckConfig
        strings.yamlCheckHeading = FrontendStrings.uiPanelConfigToolsTabsYamlSectionValidationHeading
        strings.yamlCheckIntroduction = FrontendStrings.uiPanelConfigToolsTabsYamlSectionValidationIntroduction
        strings.yamlErrors = FrontendStrings.uiPanelConfigToolsTabsYamlSectionValidationErrors
        strings.yamlInvalid = FrontendStrings.uiPanelConfigToolsTabsYamlSectionValidationInvalid
        strings.yamlReloadAll = FrontendStrings.uiPanelConfigToolsTabsYamlSectionReloadingAll
        strings.yamlReloadCore = FrontendStrings.uiPanelConfigToolsTabsYamlSectionReloadingCore
        strings.yamlReloadHeading = FrontendStrings.uiPanelConfigToolsTabsYamlSectionReloadingHeading
        strings.yamlReloadIntroduction = FrontendStrings.uiPanelConfigToolsTabsYamlSectionReloadingIntroduction
        strings.yamlReloadNames = [
            "group": FrontendStrings.uiPanelConfigToolsTabsYamlSectionReloadingGroup,
            "automation": FrontendStrings.uiPanelConfigToolsTabsYamlSectionReloadingAutomation,
            "script": FrontendStrings.uiPanelConfigToolsTabsYamlSectionReloadingScript,
            "scene": FrontendStrings.uiPanelConfigToolsTabsYamlSectionReloadingScene,
            "person": FrontendStrings.uiPanelConfigToolsTabsYamlSectionReloadingPerson,
            "zone": FrontendStrings.uiPanelConfigToolsTabsYamlSectionReloadingZone,
            "input_boolean": FrontendStrings.uiPanelConfigToolsTabsYamlSectionReloadingInputBoolean,
            "input_button": FrontendStrings.uiPanelConfigToolsTabsYamlSectionReloadingInputButton,
            "input_text": FrontendStrings.uiPanelConfigToolsTabsYamlSectionReloadingInputText,
            "input_number": FrontendStrings.uiPanelConfigToolsTabsYamlSectionReloadingInputNumber,
            "input_datetime": FrontendStrings.uiPanelConfigToolsTabsYamlSectionReloadingInputDatetime,
            "input_select": FrontendStrings.uiPanelConfigToolsTabsYamlSectionReloadingInputSelect,
            "template": FrontendStrings.uiPanelConfigToolsTabsYamlSectionReloadingTemplate,
            "universal": FrontendStrings.uiPanelConfigToolsTabsYamlSectionReloadingUniversal,
            "rest": FrontendStrings.uiPanelConfigToolsTabsYamlSectionReloadingRest,
            "command_line": FrontendStrings.uiPanelConfigToolsTabsYamlSectionReloadingCommandLine,
            "filter": FrontendStrings.uiPanelConfigToolsTabsYamlSectionReloadingFilter,
            "statistics": FrontendStrings.uiPanelConfigToolsTabsYamlSectionReloadingStatistics,
            "generic": FrontendStrings.uiPanelConfigToolsTabsYamlSectionReloadingGeneric,
            "generic_thermostat": FrontendStrings.uiPanelConfigToolsTabsYamlSectionReloadingGenericThermostat,
            "homekit": FrontendStrings.uiPanelConfigToolsTabsYamlSectionReloadingHomekit,
            "min_max": FrontendStrings.uiPanelConfigToolsTabsYamlSectionReloadingMinMax,
            "history_stats": FrontendStrings.uiPanelConfigToolsTabsYamlSectionReloadingHistoryStats,
            "trend": FrontendStrings.uiPanelConfigToolsTabsYamlSectionReloadingTrend,
            "ping": FrontendStrings.uiPanelConfigToolsTabsYamlSectionReloadingPing,
            "filesize": FrontendStrings.uiPanelConfigToolsTabsYamlSectionReloadingFilesize,
            "telegram": FrontendStrings.uiPanelConfigToolsTabsYamlSectionReloadingTelegram,
            "smtp": FrontendStrings.uiPanelConfigToolsTabsYamlSectionReloadingSmtp,
            "mqtt": FrontendStrings.uiPanelConfigToolsTabsYamlSectionReloadingMqtt,
            "rpi_gpio": FrontendStrings.uiPanelConfigToolsTabsYamlSectionReloadingRpiGpio,
            "timer": FrontendStrings.uiPanelConfigToolsTabsYamlSectionReloadingTimer,
            "themes": FrontendStrings.uiPanelConfigToolsTabsYamlSectionReloadingThemes,
        ]
        strings.yamlValid = FrontendStrings.uiPanelConfigToolsTabsYamlSectionValidationValid
        strings.yamlWarnings = FrontendStrings.uiPanelConfigToolsTabsYamlSectionValidationWarnings
        strings.assistLanguage = FrontendStrings.uiPanelConfigCoreSectionCoreCoreConfigLanguage
        strings.assistDownload = FrontendStrings.uiPanelConfigToolsTabsAssistDownloadResults
        strings.assistClear = FrontendStrings.uiPanelConfigLogsClear
        strings.eventsDocumentation = FrontendStrings.uiPanelConfigToolsTabsEventsDocumentation
        strings.eventsActiveListeners = FrontendStrings.uiPanelConfigToolsTabsEventsActiveListeners
        strings
            .eventsListenerCount = {
                $0 == 1 ? L10n.NativeHome.System.EventsListenerCount.one($0) : L10n.NativeHome.System
                    .EventsListenerCount
                    .other($0)
            }
        strings.eventsListeningTo = FrontendStrings.uiPanelConfigToolsTabsEventsListeningTo
        strings.eventsFilter = FrontendStrings.uiPanelConfigToolsTabsEventsFilterEvents
        strings.eventsFilterHelper = FrontendStrings.uiPanelConfigToolsTabsEventsFilterHelper
        strings.eventsFilterIgnored = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigToolsTabsEventsFilterIgnored,
            ["count": $0]
        ) }
        strings.eventsWaiting = FrontendStrings.uiPanelConfigToolsTabsEventsWaitingForEvents
        strings.eventsBufferDisclaimer = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigToolsTabsEventsBufferDisclaimer,
            ["count": $0]
        ) }
        strings.actionsUIMode = FrontendStrings.uiPanelConfigToolsTabsActionsUiMode
        strings.actionsYAMLMode = FrontendStrings.uiPanelConfigToolsTabsActionsYamlMode
        strings.actionsNoTemplates = FrontendStrings.uiPanelConfigToolsTabsActionsNoTemplateUiSupport
        strings.actionsAllParameters = FrontendStrings.uiPanelConfigToolsTabsActionsAllParameters
        strings.actionsYAMLParameters = FrontendStrings.uiPanelConfigToolsTabsActionsYamlParameters
        strings.actionsFillExamples = FrontendStrings.uiPanelConfigToolsTabsActionsFillExampleData
        strings.actionsCopyTemplate = FrontendStrings.uiPanelConfigToolsTabsActionsCopyClipboardTemplate
        strings.actionsIntegrationDocumentation = FrontendStrings.uiComponentsServiceControlIntegrationDoc
        strings.actionsFailed = { FrontendStrings.format(
            FrontendStrings.uiNotificationToastActionFailed,
            ["service": $0]
        ) }
        strings.actionsNoAction = FrontendStrings.uiPanelConfigToolsTabsActionsErrorsUiNoAction
        strings.actionsInvalidAction = FrontendStrings.uiPanelConfigToolsTabsActionsErrorsUiInvalidAction
        strings.actionsNoTarget = FrontendStrings.uiPanelConfigToolsTabsActionsErrorsUiNoTarget
        strings.actionsMissingField = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigToolsTabsActionsErrorsUiMissingRequiredField,
            ["key": $0]
        ) }
        strings.actionsYAMLNoAction = FrontendStrings.uiPanelConfigToolsTabsActionsErrorsYamlNoAction
        strings.actionsYAMLInvalidAction = FrontendStrings.uiPanelConfigToolsTabsActionsErrorsYamlInvalidAction
        strings.actionsYAMLNoTarget = FrontendStrings.uiPanelConfigToolsTabsActionsErrorsYamlNoTarget
        strings.actionsYAMLMissingField = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigToolsTabsActionsErrorsYamlMissingRequiredField,
            ["key": $0]
        ) }
        return strings
    }
}
