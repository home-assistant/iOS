import HADashboardPanelsKit
import Shared

private typealias Words = L10n.NativeHome.Integrations.ZwaveJs

extension DashboardZWaveJSStrings {
    /// The Z-Wave panel's words in the user's language, from the app's translations.
    static var app: DashboardZWaveJSStrings {
        var strings = DashboardZWaveJSStrings()
        strings.navigationGeneral = FrontendStrings.uiPanelConfigZwaveJsNavigationGeneral
        strings.navigationStatistics = FrontendStrings.uiPanelConfigZwaveJsNavigationStatistics
        strings.navigationLogs = FrontendStrings.uiPanelConfigZwaveJsNavigationLogs
        strings.navigationVisualization = FrontendStrings.uiPanelConfigZwaveJsNavigationVisualization
        strings.commonNetwork = FrontendStrings.uiPanelConfigZwaveJsCommonNetwork
        strings.commonNodeId = FrontendStrings.uiPanelConfigZwaveJsCommonNodeId
        strings.commonHomeId = FrontendStrings.uiPanelConfigZwaveJsCommonHomeId
        strings.commonSource = FrontendStrings.uiPanelConfigZwaveJsCommonSource
        strings.commonBack = FrontendStrings.uiPanelConfigZwaveJsCommonBack
        strings.commonAddNode = FrontendStrings.uiPanelConfigZwaveJsCommonAddNode
        strings.commonRemoveNode = FrontendStrings.uiPanelConfigZwaveJsCommonRemoveNode
        strings.commonRemoveANode = FrontendStrings.uiPanelConfigZwaveJsCommonRemoveANode
        strings.commonRebuildNetworkRoutes = FrontendStrings.uiPanelConfigZwaveJsCommonRebuildNetworkRoutes
        strings.commonInProgressInclusionExclusion = FrontendStrings
            .uiPanelConfigZwaveJsCommonInProgressInclusionExclusion
        strings.commonCancelInclusionExclusion = FrontendStrings.uiPanelConfigZwaveJsCommonCancelInclusionExclusion
        strings.dashboardNetworkCardTitle = FrontendStrings.uiPanelConfigZwaveJsDashboardNetworkCardTitle
        strings.dashboardShowMap = FrontendStrings.uiPanelConfigZwaveJsDashboardShowMap
        strings.dashboardOptionsTitle = FrontendStrings.uiPanelConfigZwaveJsDashboardOptionsTitle
        strings.dashboardOptionsDescription = FrontendStrings.uiPanelConfigZwaveJsDashboardOptionsDescription
        strings.dashboardNetworkInfoTitle = FrontendStrings.uiPanelConfigZwaveJsDashboardNetworkInfoTitle
        strings.dashboardNetworkInfoDescription = FrontendStrings.uiPanelConfigZwaveJsDashboardNetworkInfoDescription
        strings.dashboardVisualizationDescription = FrontendStrings
            .uiPanelConfigZwaveJsDashboardVisualizationDescription
        strings.dashboardStatisticsDescription = FrontendStrings.uiPanelConfigZwaveJsDashboardStatisticsDescription
        strings.dashboardLogsDescription = FrontendStrings.uiPanelConfigZwaveJsDashboardLogsDescription
        strings.dashboardAnalyticsTitle = FrontendStrings.uiPanelConfigZwaveJsDashboardAnalyticsTitle
        strings.dashboardAnalyticsDescription = FrontendStrings.uiPanelConfigZwaveJsDashboardAnalyticsDescription
        strings.dashboardAnalyticsOn = FrontendStrings.uiPanelConfigZwaveJsDashboardAnalyticsOn
        strings.dashboardAnalyticsOff = FrontendStrings.uiPanelConfigZwaveJsDashboardAnalyticsOff
        strings.dashboardDriverVersion = FrontendStrings.uiPanelConfigZwaveJsDashboardDriverVersion
        strings.dashboardServerVersion = FrontendStrings.uiPanelConfigZwaveJsDashboardServerVersion
        strings.dashboardHomeId = FrontendStrings.uiPanelConfigZwaveJsDashboardHomeId
        strings.dashboardRfRegion = FrontendStrings.uiPanelConfigZwaveJsDashboardRfRegion
        strings.dashboardServerUrl = FrontendStrings.uiPanelConfigZwaveJsDashboardServerUrl
        strings.dashboardDevices = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigZwaveJsDashboardDevices,
            ["count": $0]
        ) }
        strings.dashboardDeviceCount = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigZwaveJsDashboardDeviceCount,
            ["count": $0]
        ) }
        strings.dashboardEntityCount = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigZwaveJsDashboardEntityCount,
            ["count": $0]
        ) }
        strings.dashboardProvisionedDevices = FrontendStrings.uiPanelConfigZwaveJsDashboardProvisionedDevices
        strings.dashboardProvisionedCount = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigZwaveJsDashboardProvisionedCount,
            ["count": $0]
        ) }
        strings.dashboardNotIncluded = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigZwaveJsDashboardNotIncluded,
            ["count": $0]
        ) }
        strings.dashboardNotReady = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigZwaveJsDashboardNotReady,
            ["count": $0]
        ) }
        strings.dashboardDevicesOffline = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigZwaveJsDashboardDevicesOffline,
            ["count": $0]
        ) }
        strings.dashboardRebuildRoutesDescription = FrontendStrings
            .uiPanelConfigZwaveJsDashboardRebuildRoutesDescription
        strings.dashboardRebuildRoutesAction = FrontendStrings.uiPanelConfigZwaveJsDashboardRebuildRoutesAction
        strings.dashboardRemoveNodeDescription = FrontendStrings.uiPanelConfigZwaveJsDashboardRemoveNodeDescription
        strings.dashboardRemoveNodeAction = FrontendStrings.uiPanelConfigZwaveJsDashboardRemoveNodeAction
        strings.dashboardNvmBackupTitle = FrontendStrings.uiPanelConfigZwaveJsDashboardNvmBackupTitle
        strings.dashboardNvmBackupDownloadBackup = FrontendStrings.uiPanelConfigZwaveJsDashboardNvmBackupDownloadBackup
        strings.dashboardNvmBackupDownloadBackupDescription = FrontendStrings
            .uiPanelConfigZwaveJsDashboardNvmBackupDownloadBackupDescription
        strings.dashboardNvmBackupDownloadAction = FrontendStrings.uiPanelConfigZwaveJsDashboardNvmBackupDownloadAction
        strings.dashboardNvmBackupRestoreBackup = FrontendStrings.uiPanelConfigZwaveJsDashboardNvmBackupRestoreBackup
        strings.dashboardNvmBackupRestoreBackupDescription = FrontendStrings
            .uiPanelConfigZwaveJsDashboardNvmBackupRestoreBackupDescription
        strings.dashboardNvmBackupRestoreAction = FrontendStrings.uiPanelConfigZwaveJsDashboardNvmBackupRestoreAction
        strings.dashboardNvmBackupBackupFailed = FrontendStrings.uiPanelConfigZwaveJsDashboardNvmBackupBackupFailed
        strings.dashboardNvmBackupRestoreComplete = FrontendStrings
            .uiPanelConfigZwaveJsDashboardNvmBackupRestoreComplete
        strings.dashboardNvmBackupRestoreFailed = FrontendStrings.uiPanelConfigZwaveJsDashboardNvmBackupRestoreFailed
        strings.dashboardNvmBackupCreating = FrontendStrings.uiPanelConfigZwaveJsDashboardNvmBackupCreating
        strings.dashboardNvmBackupRestoring = FrontendStrings.uiPanelConfigZwaveJsDashboardNvmBackupRestoring
        strings.dashboardNvmBackupMigrate = FrontendStrings.uiPanelConfigZwaveJsDashboardNvmBackupMigrate
        strings.dashboardNvmBackupMigrateDescription = FrontendStrings
            .uiPanelConfigZwaveJsDashboardNvmBackupMigrateDescription
        strings.dashboardNvmBackupMigrateAction = FrontendStrings.uiPanelConfigZwaveJsDashboardNvmBackupMigrateAction
        strings.dashboardDataCollectionTitle = FrontendStrings.uiPanelConfigZwaveJsDashboardDataCollectionTitle
        strings.dashboardDataCollectionInfo = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigZwaveJsDashboardDataCollectionInfo,
            ["documentation_link": $0]
        ) }
        strings.dashboardDataCollectionDocumentationLink = FrontendStrings
            .uiPanelConfigZwaveJsDashboardDataCollectionDocumentationLink
        strings.dashboardDataCollectionToggleTitle = FrontendStrings
            .uiPanelConfigZwaveJsDashboardDataCollectionToggleTitle
        strings.dashboardDataCollectionToggleDescription = FrontendStrings
            .uiPanelConfigZwaveJsDashboardDataCollectionToggleDescription
        strings.dashboardStatisticsTitle = FrontendStrings.uiPanelConfigZwaveJsDashboardStatisticsTitle
        strings.dashboardStatisticsMessagesTxLabel = FrontendStrings
            .uiPanelConfigZwaveJsDashboardStatisticsMessagesTxLabel
        strings.dashboardStatisticsMessagesTxTooltip = FrontendStrings
            .uiPanelConfigZwaveJsDashboardStatisticsMessagesTxTooltip
        strings.dashboardStatisticsMessagesRxLabel = FrontendStrings
            .uiPanelConfigZwaveJsDashboardStatisticsMessagesRxLabel
        strings.dashboardStatisticsMessagesRxTooltip = FrontendStrings
            .uiPanelConfigZwaveJsDashboardStatisticsMessagesRxTooltip
        strings.dashboardStatisticsMessagesDroppedTxLabel = FrontendStrings
            .uiPanelConfigZwaveJsDashboardStatisticsMessagesDroppedTxLabel
        strings.dashboardStatisticsMessagesDroppedTxTooltip = FrontendStrings
            .uiPanelConfigZwaveJsDashboardStatisticsMessagesDroppedTxTooltip
        strings.dashboardStatisticsMessagesDroppedRxLabel = FrontendStrings
            .uiPanelConfigZwaveJsDashboardStatisticsMessagesDroppedRxLabel
        strings.dashboardStatisticsMessagesDroppedRxTooltip = FrontendStrings
            .uiPanelConfigZwaveJsDashboardStatisticsMessagesDroppedRxTooltip
        strings.dashboardStatisticsNakLabel = FrontendStrings.uiPanelConfigZwaveJsDashboardStatisticsNakLabel
        strings.dashboardStatisticsNakTooltip = FrontendStrings.uiPanelConfigZwaveJsDashboardStatisticsNakTooltip
        strings.dashboardStatisticsCanLabel = FrontendStrings.uiPanelConfigZwaveJsDashboardStatisticsCanLabel
        strings.dashboardStatisticsCanTooltip = FrontendStrings.uiPanelConfigZwaveJsDashboardStatisticsCanTooltip
        strings.dashboardStatisticsTimeoutAckLabel = FrontendStrings
            .uiPanelConfigZwaveJsDashboardStatisticsTimeoutAckLabel
        strings.dashboardStatisticsTimeoutAckTooltip = FrontendStrings
            .uiPanelConfigZwaveJsDashboardStatisticsTimeoutAckTooltip
        strings.dashboardStatisticsTimeoutResponseLabel = FrontendStrings
            .uiPanelConfigZwaveJsDashboardStatisticsTimeoutResponseLabel
        strings.dashboardStatisticsTimeoutResponseTooltip = FrontendStrings
            .uiPanelConfigZwaveJsDashboardStatisticsTimeoutResponseTooltip
        strings.dashboardStatisticsTimeoutCallbackLabel = FrontendStrings
            .uiPanelConfigZwaveJsDashboardStatisticsTimeoutCallbackLabel
        strings.dashboardStatisticsTimeoutCallbackTooltip = FrontendStrings
            .uiPanelConfigZwaveJsDashboardStatisticsTimeoutCallbackTooltip
        strings.deviceInfoZwaveInfo = FrontendStrings.uiPanelConfigZwaveJsDeviceInfoZwaveInfo
        strings.deviceInfoNodeId = FrontendStrings.uiPanelConfigZwaveJsDeviceInfoNodeId
        strings.deviceInfoNodeReady = FrontendStrings.uiPanelConfigZwaveJsDeviceInfoNodeReady
        strings.deviceInfoDeviceConfig = FrontendStrings.uiPanelConfigZwaveJsDeviceInfoDeviceConfig
        strings.deviceInfoReinterviewDevice = FrontendStrings.uiPanelConfigZwaveJsDeviceInfoReinterviewDevice
        strings.deviceInfoRefreshValues = FrontendStrings.uiPanelConfigZwaveJsDeviceInfoRefreshValues
        strings.deviceInfoRebuildRoutes = FrontendStrings.uiPanelConfigZwaveJsDeviceInfoRebuildRoutes
        strings.deviceInfoUpdateFirmware = FrontendStrings.uiPanelConfigZwaveJsDeviceInfoUpdateFirmware
        strings.deviceInfoHighestSecurity = FrontendStrings.uiPanelConfigZwaveJsDeviceInfoHighestSecurity
        strings.deviceInfoHardResetController = FrontendStrings.uiPanelConfigZwaveJsDeviceInfoHardResetController
        strings.deviceInfoUnknown = FrontendStrings.uiPanelConfigZwaveJsDeviceInfoUnknown
        strings.deviceInfoZwavePlus = FrontendStrings.uiPanelConfigZwaveJsDeviceInfoZwavePlus
        strings.deviceInfoZwavePlusVersion = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigZwaveJsDeviceInfoZwavePlusVersion,
            ["version": $0]
        ) }
        strings.deviceInfoNodeStatistics = FrontendStrings.uiPanelConfigZwaveJsDeviceInfoNodeStatistics
        strings.deviceInfoCustomDeviceConfig = FrontendStrings.uiPanelConfigZwaveJsDeviceInfoCustomDeviceConfig
        strings.rfRegionsEurope = FrontendStrings.uiPanelConfigZwaveJsRfRegionsEurope
        strings.rfRegionsUsa = FrontendStrings.uiPanelConfigZwaveJsRfRegionsUsa
        strings.rfRegionsAustraliaNewZealand = FrontendStrings.uiPanelConfigZwaveJsRfRegionsAustraliaNewZealand
        strings.rfRegionsHongKong = FrontendStrings.uiPanelConfigZwaveJsRfRegionsHongKong
        strings.rfRegionsIndia = FrontendStrings.uiPanelConfigZwaveJsRfRegionsIndia
        strings.rfRegionsIsrael = FrontendStrings.uiPanelConfigZwaveJsRfRegionsIsrael
        strings.rfRegionsRussia = FrontendStrings.uiPanelConfigZwaveJsRfRegionsRussia
        strings.rfRegionsChina = FrontendStrings.uiPanelConfigZwaveJsRfRegionsChina
        strings.rfRegionsUsaLongRange = FrontendStrings.uiPanelConfigZwaveJsRfRegionsUsaLongRange
        strings.rfRegionsEuropeLongRange = FrontendStrings.uiPanelConfigZwaveJsRfRegionsEuropeLongRange
        strings.rfRegionsJapan = FrontendStrings.uiPanelConfigZwaveJsRfRegionsJapan
        strings.rfRegionsKorea = FrontendStrings.uiPanelConfigZwaveJsRfRegionsKorea
        strings.rfRegionsUnknown = FrontendStrings.uiPanelConfigZwaveJsRfRegionsUnknown
        strings.rfRegionsDefaultEu = FrontendStrings.uiPanelConfigZwaveJsRfRegionsDefaultEu
        strings.hardResetControllerNotStartedTitle = FrontendStrings
            .uiPanelConfigZwaveJsHardResetControllerNotStartedTitle
        strings.hardResetControllerNotStartedBody = FrontendStrings
            .uiPanelConfigZwaveJsHardResetControllerNotStartedBody
        strings.hardResetControllerInProgressTitle = FrontendStrings
            .uiPanelConfigZwaveJsHardResetControllerInProgressTitle
        strings.hardResetControllerInProgressBody = FrontendStrings
            .uiPanelConfigZwaveJsHardResetControllerInProgressBody
        strings.hardResetControllerDoneTitle = FrontendStrings.uiPanelConfigZwaveJsHardResetControllerDoneTitle
        strings.hardResetControllerDoneBody = FrontendStrings.uiPanelConfigZwaveJsHardResetControllerDoneBody
        strings.hardResetControllerConfirmation = FrontendStrings.uiPanelConfigZwaveJsHardResetControllerConfirmation
        strings.nodeStatisticsTitle = FrontendStrings.uiPanelConfigZwaveJsNodeStatisticsTitle
        strings.nodeStatisticsCommandsTxLabel = FrontendStrings.uiPanelConfigZwaveJsNodeStatisticsCommandsTxLabel
        strings.nodeStatisticsCommandsTxTooltip = FrontendStrings.uiPanelConfigZwaveJsNodeStatisticsCommandsTxTooltip
        strings.nodeStatisticsCommandsRxLabel = FrontendStrings.uiPanelConfigZwaveJsNodeStatisticsCommandsRxLabel
        strings.nodeStatisticsCommandsRxTooltip = FrontendStrings.uiPanelConfigZwaveJsNodeStatisticsCommandsRxTooltip
        strings.nodeStatisticsCommandsDroppedTxLabel = FrontendStrings
            .uiPanelConfigZwaveJsNodeStatisticsCommandsDroppedTxLabel
        strings.nodeStatisticsCommandsDroppedTxTooltip = FrontendStrings
            .uiPanelConfigZwaveJsNodeStatisticsCommandsDroppedTxTooltip
        strings.nodeStatisticsCommandsDroppedRxLabel = FrontendStrings
            .uiPanelConfigZwaveJsNodeStatisticsCommandsDroppedRxLabel
        strings.nodeStatisticsCommandsDroppedRxTooltip = FrontendStrings
            .uiPanelConfigZwaveJsNodeStatisticsCommandsDroppedRxTooltip
        strings.nodeStatisticsTimeoutResponseLabel = FrontendStrings
            .uiPanelConfigZwaveJsNodeStatisticsTimeoutResponseLabel
        strings.nodeStatisticsTimeoutResponseTooltip = FrontendStrings
            .uiPanelConfigZwaveJsNodeStatisticsTimeoutResponseTooltip
        strings.nodeStatisticsRttLabel = FrontendStrings.uiPanelConfigZwaveJsNodeStatisticsRttLabel
        strings.nodeStatisticsRttTooltip = FrontendStrings.uiPanelConfigZwaveJsNodeStatisticsRttTooltip
        strings.nodeStatisticsRssiLabel = FrontendStrings.uiPanelConfigZwaveJsNodeStatisticsRssiLabel
        strings.nodeStatisticsRssiTooltip = FrontendStrings.uiPanelConfigZwaveJsNodeStatisticsRssiTooltip
        strings.nodeStatisticsLwr = FrontendStrings.uiPanelConfigZwaveJsNodeStatisticsLwr
        strings.nodeStatisticsNlwr = FrontendStrings.uiPanelConfigZwaveJsNodeStatisticsNlwr
        strings.routeStatisticsProtocolLabel = FrontendStrings.uiPanelConfigZwaveJsRouteStatisticsProtocolLabel
        strings.routeStatisticsProtocolTooltip = FrontendStrings.uiPanelConfigZwaveJsRouteStatisticsProtocolTooltip
        strings.routeStatisticsProtocolProtocolDataRateZWave9k6 = FrontendStrings
            .uiPanelConfigZwaveJsRouteStatisticsProtocolProtocolDataRateZWave9k6
        strings.routeStatisticsProtocolProtocolDataRateZWave40k = FrontendStrings
            .uiPanelConfigZwaveJsRouteStatisticsProtocolProtocolDataRateZWave40k
        strings.routeStatisticsProtocolProtocolDataRateZWave100k =
            FrontendStrings.uiPanelConfigZwaveJsRouteStatisticsProtocolProtocolDataRateZWave100k
        strings.routeStatisticsProtocolProtocolDataRateLongRange100k =
            FrontendStrings.uiPanelConfigZwaveJsRouteStatisticsProtocolProtocolDataRateLongRange100k
        strings.routeStatisticsDataRateLabel = FrontendStrings.uiPanelConfigZwaveJsRouteStatisticsDataRateLabel
        strings.routeStatisticsDataRateTooltip = FrontendStrings.uiPanelConfigZwaveJsRouteStatisticsDataRateTooltip
        strings.routeStatisticsDataRateProtocolDataRateZWave9k6 = FrontendStrings
            .uiPanelConfigZwaveJsRouteStatisticsDataRateProtocolDataRateZWave9k6
        strings.routeStatisticsDataRateProtocolDataRateZWave40k = FrontendStrings
            .uiPanelConfigZwaveJsRouteStatisticsDataRateProtocolDataRateZWave40k
        strings.routeStatisticsDataRateProtocolDataRateZWave100k =
            FrontendStrings.uiPanelConfigZwaveJsRouteStatisticsDataRateProtocolDataRateZWave100k
        strings.routeStatisticsDataRateProtocolDataRateLongRange100k =
            FrontendStrings.uiPanelConfigZwaveJsRouteStatisticsDataRateProtocolDataRateLongRange100k
        strings.routeStatisticsRepeatersLabel = FrontendStrings.uiPanelConfigZwaveJsRouteStatisticsRepeatersLabel
        strings.routeStatisticsRepeatersTooltip = FrontendStrings.uiPanelConfigZwaveJsRouteStatisticsRepeatersTooltip
        strings.routeStatisticsRepeatersRepeaters = FrontendStrings
            .uiPanelConfigZwaveJsRouteStatisticsRepeatersRepeaters
        strings.routeStatisticsRepeatersRssi = FrontendStrings.uiPanelConfigZwaveJsRouteStatisticsRepeatersRssi
        strings.routeStatisticsRepeatersDirect = FrontendStrings.uiPanelConfigZwaveJsRouteStatisticsRepeatersDirect
        strings.routeStatisticsRssiLabel = FrontendStrings.uiPanelConfigZwaveJsRouteStatisticsRssiLabel
        strings.routeStatisticsRssiTooltip = FrontendStrings.uiPanelConfigZwaveJsRouteStatisticsRssiTooltip
        strings.routeStatisticsRouteFailedBetweenLabel = FrontendStrings
            .uiPanelConfigZwaveJsRouteStatisticsRouteFailedBetweenLabel
        strings.routeStatisticsRouteFailedBetweenTooltip = FrontendStrings
            .uiPanelConfigZwaveJsRouteStatisticsRouteFailedBetweenTooltip
        strings.routeStatisticsRouteFailedBetweenNotApplicable = FrontendStrings
            .uiPanelConfigZwaveJsRouteStatisticsRouteFailedBetweenNotApplicable
        strings.rssiUnit = FrontendStrings.uiPanelConfigZwaveJsRssiUnit
        strings.rssiRssiErrorNotAvailable = FrontendStrings.uiPanelConfigZwaveJsRssiRssiErrorNotAvailable
        strings.rssiRssiErrorReceiverSaturated = FrontendStrings.uiPanelConfigZwaveJsRssiRssiErrorReceiverSaturated
        strings.rssiRssiErrorNoSignalDetected = FrontendStrings.uiPanelConfigZwaveJsRssiRssiErrorNoSignalDetected
        strings.nodeConfigHeader = FrontendStrings.uiPanelConfigZwaveJsNodeConfigHeader
        strings.nodeConfigIntroduction = FrontendStrings.uiPanelConfigZwaveJsNodeConfigIntroduction
        strings.nodeConfigAttribution = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigZwaveJsNodeConfigAttribution,
            ["device_database": $0]
        ) }
        strings.nodeConfigEndpoint = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigZwaveJsNodeConfigEndpoint,
            ["endpoint": $0]
        ) }
        strings.nodeConfigZwaveJsDeviceDatabase = FrontendStrings.uiPanelConfigZwaveJsNodeConfigZwaveJsDeviceDatabase
        strings.nodeConfigBatteryDeviceNotice = FrontendStrings.uiPanelConfigZwaveJsNodeConfigBatteryDeviceNotice
        strings.nodeConfigParameterIsReadOnly = FrontendStrings.uiPanelConfigZwaveJsNodeConfigParameterIsReadOnly
        strings.nodeConfigBetweenMinMax = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigZwaveJsNodeConfigBetweenMinMax,
            ["min": $0, "max": $1]
        ) }
        strings.nodeConfigErrorNotInRange = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigZwaveJsNodeConfigErrorNotInRange,
            ["min": $0, "max": $1]
        ) }
        strings.nodeConfigErrorNotNumeric = FrontendStrings.uiPanelConfigZwaveJsNodeConfigErrorNotNumeric
        strings.nodeConfigErrorRequired = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigZwaveJsNodeConfigErrorRequired,
            ["entity": $0]
        ) }
        strings.nodeConfigErrorDeviceNotFound = FrontendStrings.uiPanelConfigZwaveJsNodeConfigErrorDeviceNotFound
        strings.nodeConfigSetParamAccepted = FrontendStrings.uiPanelConfigZwaveJsNodeConfigSetParamAccepted
        strings.nodeConfigSetParamQueued = FrontendStrings.uiPanelConfigZwaveJsNodeConfigSetParamQueued
        strings.nodeConfigSetParamError = FrontendStrings.uiPanelConfigZwaveJsNodeConfigSetParamError
        strings.nodeConfigParameter = FrontendStrings.uiPanelConfigZwaveJsNodeConfigParameter
        strings.nodeConfigBitmask = FrontendStrings.uiPanelConfigZwaveJsNodeConfigBitmask
        strings.nodeConfigSize = FrontendStrings.uiPanelConfigZwaveJsNodeConfigSize
        strings.nodeConfigValue = FrontendStrings.uiPanelConfigZwaveJsNodeConfigValue
        strings.nodeConfigFormat = FrontendStrings.uiPanelConfigZwaveJsNodeConfigFormat
        strings.nodeConfigCustomConfig = FrontendStrings.uiPanelConfigZwaveJsNodeConfigCustomConfig
        strings.nodeConfigCustomConfigDescription = FrontendStrings
            .uiPanelConfigZwaveJsNodeConfigCustomConfigDescription
        strings.nodeConfigGetValue = FrontendStrings.uiPanelConfigZwaveJsNodeConfigGetValue
        strings.nodeConfigSetValue = FrontendStrings.uiPanelConfigZwaveJsNodeConfigSetValue
        strings.nodeConfigSigned = FrontendStrings.uiPanelConfigZwaveJsNodeConfigSigned
        strings.nodeConfigUnsigned = FrontendStrings.uiPanelConfigZwaveJsNodeConfigUnsigned
        strings.nodeConfigEnumerated = FrontendStrings.uiPanelConfigZwaveJsNodeConfigEnumerated
        strings.nodeConfigBitfield = FrontendStrings.uiPanelConfigZwaveJsNodeConfigBitfield
        strings.nodeConfigResetToDefaultButtonLabel = FrontendStrings
            .uiPanelConfigZwaveJsNodeConfigResetToDefaultButtonLabel
        strings.nodeConfigResetToDefaultDialogTitle = FrontendStrings
            .uiPanelConfigZwaveJsNodeConfigResetToDefaultDialogTitle
        strings.nodeConfigResetToDefaultDialogText = FrontendStrings
            .uiPanelConfigZwaveJsNodeConfigResetToDefaultDialogText
        strings.nodeConfigResetToDefaultDialogTextLoading = FrontendStrings
            .uiPanelConfigZwaveJsNodeConfigResetToDefaultDialogTextLoading
        strings.nodeConfigResetToDefaultDialogTextSuccess = FrontendStrings
            .uiPanelConfigZwaveJsNodeConfigResetToDefaultDialogTextSuccess
        strings.nodeConfigResetToDefaultDialogTextError = FrontendStrings
            .uiPanelConfigZwaveJsNodeConfigResetToDefaultDialogTextError
        strings.nodeConfigResetToDefaultDialogReset = FrontendStrings
            .uiPanelConfigZwaveJsNodeConfigResetToDefaultDialogReset
        strings.nodeConfigResetToDefaultDialogCancel = FrontendStrings
            .uiPanelConfigZwaveJsNodeConfigResetToDefaultDialogCancel
        strings.nodeConfigDefault = FrontendStrings.uiPanelConfigZwaveJsNodeConfigDefault
        strings.networkStatusOnline = FrontendStrings.uiPanelConfigZwaveJsNetworkStatusOnline
        strings.networkStatusOffline = FrontendStrings.uiPanelConfigZwaveJsNetworkStatusOffline
        strings.networkStatusOnlineNamed = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigZwaveJsNetworkStatusOnlineNamed,
            ["name": $0]
        ) }
        strings.networkStatusOfflineNamed = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigZwaveJsNetworkStatusOfflineNamed,
            ["name": $0]
        ) }
        strings.addNodeTitle = FrontendStrings.uiPanelConfigZwaveJsAddNodeTitle
        strings.addNodeSearchingDevices = FrontendStrings.uiPanelConfigZwaveJsAddNodeSearchingDevices
        strings.addNodeFollowDeviceInstructions = FrontendStrings.uiPanelConfigZwaveJsAddNodeFollowDeviceInstructions
        strings.addNodeSecurityOptions = FrontendStrings.uiPanelConfigZwaveJsAddNodeSecurityOptions
        strings.addNodeChooseInclusionStrategy = FrontendStrings.uiPanelConfigZwaveJsAddNodeChooseInclusionStrategy
        strings.addNodeAddDeviceFailed = FrontendStrings.uiPanelConfigZwaveJsAddNodeAddDeviceFailed
        strings.addNodeInclusionFailed = FrontendStrings.uiPanelConfigZwaveJsAddNodeInclusionFailed
        strings.addNodeGettingDeviceInformation = FrontendStrings.uiPanelConfigZwaveJsAddNodeGettingDeviceInformation
        strings.addNodeSavingDevice = FrontendStrings.uiPanelConfigZwaveJsAddNodeSavingDevice
        strings.addNodeCheckLogs = FrontendStrings.uiPanelConfigZwaveJsAddNodeCheckLogs
        strings.addNodeTimeoutError = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigZwaveJsAddNodeTimeoutError,
            ["minutes": $0]
        ) }
        strings.addNodeSelectMethodQrCodeWebcam = FrontendStrings.uiPanelConfigZwaveJsAddNodeSelectMethodQrCodeWebcam
        strings.addNodeSelectMethodQrCodeWebcamDescription = FrontendStrings
            .uiPanelConfigZwaveJsAddNodeSelectMethodQrCodeWebcamDescription
        strings.addNodeSelectMethodQrCodeManual = FrontendStrings.uiPanelConfigZwaveJsAddNodeSelectMethodQrCodeManual
        strings.addNodeSelectMethodQrCodeManualDescription = FrontendStrings
            .uiPanelConfigZwaveJsAddNodeSelectMethodQrCodeManualDescription
        strings.addNodeSelectMethodSearchDevice = FrontendStrings.uiPanelConfigZwaveJsAddNodeSelectMethodSearchDevice
        strings.addNodeSelectMethodSearchDeviceDescription = FrontendStrings
            .uiPanelConfigZwaveJsAddNodeSelectMethodSearchDeviceDescription
        strings.addNodeQrManualTitle = FrontendStrings.uiPanelConfigZwaveJsAddNodeQrManualTitle
        strings.addNodeQrManualText = FrontendStrings.uiPanelConfigZwaveJsAddNodeQrManualText
        strings.addNodeQrManualPlaceholder = FrontendStrings.uiPanelConfigZwaveJsAddNodeQrManualPlaceholder
        strings.addNodeQrScanCode = FrontendStrings.uiPanelConfigZwaveJsAddNodeQrScanCode
        strings.addNodeQrOtherAddOptions = FrontendStrings.uiPanelConfigZwaveJsAddNodeQrOtherAddOptions
        strings.addNodeQrInvalidCode = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigZwaveJsAddNodeQrInvalidCode,
            ["code": $0]
        ) }
        strings.addNodeQrUnsupportedCode = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigZwaveJsAddNodeQrUnsupportedCode,
            ["code": $0]
        ) }
        strings.addNodeSpecificDeviceTitle = FrontendStrings.uiPanelConfigZwaveJsAddNodeSpecificDeviceTitle
        strings.addNodeSpecificDeviceTurnOnDevice = FrontendStrings
            .uiPanelConfigZwaveJsAddNodeSpecificDeviceTurnOnDevice
        strings.addNodeSpecificDeviceTurnOnDeviceDescription = FrontendStrings
            .uiPanelConfigZwaveJsAddNodeSpecificDeviceTurnOnDeviceDescription
        strings.addNodeSpecificDeviceAddAnotherZWaveDevice = FrontendStrings
            .uiPanelConfigZwaveJsAddNodeSpecificDeviceAddAnotherZWaveDevice
        strings.addNodeSpecificDeviceCloseDescription = FrontendStrings
            .uiPanelConfigZwaveJsAddNodeSpecificDeviceCloseDescription
        strings.addNodeSelectStrategyTitle = FrontendStrings.uiPanelConfigZwaveJsAddNodeSelectStrategyTitle
        strings.addNodeSelectStrategyDefaultLabel = FrontendStrings
            .uiPanelConfigZwaveJsAddNodeSelectStrategyDefaultLabel
        strings.addNodeSelectStrategyDefaultDescription = FrontendStrings
            .uiPanelConfigZwaveJsAddNodeSelectStrategyDefaultDescription
        strings.addNodeSelectStrategyS0Label = FrontendStrings.uiPanelConfigZwaveJsAddNodeSelectStrategyS0Label
        strings.addNodeSelectStrategyS0Description = FrontendStrings
            .uiPanelConfigZwaveJsAddNodeSelectStrategyS0Description
        strings.addNodeSelectStrategyInsecureLabel = FrontendStrings
            .uiPanelConfigZwaveJsAddNodeSelectStrategyInsecureLabel
        strings.addNodeSelectStrategyInsecureDescription = FrontendStrings
            .uiPanelConfigZwaveJsAddNodeSelectStrategyInsecureDescription
        strings.addNodeSelectStrategyInclusionStrategy = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigZwaveJsAddNodeSelectStrategyInclusionStrategy,
            ["strategy": $0]
        ) }
        strings.addNodeConfigureDeviceTitle = FrontendStrings.uiPanelConfigZwaveJsAddNodeConfigureDeviceTitle
        strings.addNodeConfigureDeviceDeviceName = FrontendStrings.uiPanelConfigZwaveJsAddNodeConfigureDeviceDeviceName
        strings.addNodeConfigureDeviceDeviceArea = FrontendStrings.uiPanelConfigZwaveJsAddNodeConfigureDeviceDeviceArea
        strings.addNodeConfigureDeviceChooseNetworkType = FrontendStrings
            .uiPanelConfigZwaveJsAddNodeConfigureDeviceChooseNetworkType
        strings.addNodeConfigureDeviceLongRangeDescription = FrontendStrings
            .uiPanelConfigZwaveJsAddNodeConfigureDeviceLongRangeDescription
        strings.addNodeConfigureDeviceMeshLabel = FrontendStrings.uiPanelConfigZwaveJsAddNodeConfigureDeviceMeshLabel
        strings.addNodeConfigureDeviceMeshDescription = FrontendStrings
            .uiPanelConfigZwaveJsAddNodeConfigureDeviceMeshDescription
        strings.addNodeConfigureDeviceAddDevice = FrontendStrings.uiPanelConfigZwaveJsAddNodeConfigureDeviceAddDevice
        strings.addNodeConfigureDeviceSaveDeviceFailed = FrontendStrings
            .uiPanelConfigZwaveJsAddNodeConfigureDeviceSaveDeviceFailed
        strings.addNodeValidateDskPinTitle = FrontendStrings.uiPanelConfigZwaveJsAddNodeValidateDskPinTitle
        strings.addNodeValidateDskPinText = FrontendStrings.uiPanelConfigZwaveJsAddNodeValidateDskPinText
        strings.addNodeValidateDskPinPlaceholder = FrontendStrings.uiPanelConfigZwaveJsAddNodeValidateDskPinPlaceholder
        strings.addNodeAddedInsecureTitle = FrontendStrings.uiPanelConfigZwaveJsAddNodeAddedInsecureTitle
        strings.addNodeAddedInsecureText = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigZwaveJsAddNodeAddedInsecureText,
            ["name": $0]
        ) }
        strings.addNodeAddedInsecureAddedInsecurelyText = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigZwaveJsAddNodeAddedInsecureAddedInsecurelyText,
            ["deviceName": $0]
        ) }
        strings.addNodeAddedInsecureTryAgainText = FrontendStrings.uiPanelConfigZwaveJsAddNodeAddedInsecureTryAgainText
        strings.addNodeAddedInsecureViewDevice = FrontendStrings.uiPanelConfigZwaveJsAddNodeAddedInsecureViewDevice
        strings.addNodeAddedInsecureLowSecurityReason0 = Words.addNodeAddedInsecureLowSecurityReason0
        strings.addNodeAddedInsecureLowSecurityReason1 = Words.addNodeAddedInsecureLowSecurityReason1
        strings.addNodeAddedInsecureLowSecurityReason2 = Words.addNodeAddedInsecureLowSecurityReason2
        strings.addNodeAddedInsecureLowSecurityReason3 = Words.addNodeAddedInsecureLowSecurityReason3
        strings.addNodeAddedInsecureLowSecurityReason4 = Words.addNodeAddedInsecureLowSecurityReason4
        strings.addNodeAddedInsecureLowSecurityReason5 = Words.addNodeAddedInsecureLowSecurityReason5
        strings.addNodeAddedInsecureLowSecurityReason6 = Words.addNodeAddedInsecureLowSecurityReason6
        strings.addNodeAddedInsecureLowSecurityReason7 = Words.addNodeAddedInsecureLowSecurityReason7
        strings.addNodeAddedInsecureLowSecurityReason8 = Words.addNodeAddedInsecureLowSecurityReason8
        strings.addNodeAddedInsecureLowSecurityReason9 = Words.addNodeAddedInsecureLowSecurityReason9
        strings.addNodeGrantSecurityClassesTitle = FrontendStrings.uiPanelConfigZwaveJsAddNodeGrantSecurityClassesTitle
        strings.addNodeGrantSecurityClassesDescription = FrontendStrings
            .uiPanelConfigZwaveJsAddNodeGrantSecurityClassesDescription
        strings.provisionedCaption = FrontendStrings.uiPanelConfigZwaveJsProvisionedCaption
        strings.provisionedName = FrontendStrings.uiPanelConfigZwaveJsProvisionedName
        strings.provisionedDsk = FrontendStrings.uiPanelConfigZwaveJsProvisionedDsk
        strings.provisionedSecurityClasses = FrontendStrings.uiPanelConfigZwaveJsProvisionedSecurityClasses
        strings.provisionedUnprovision = FrontendStrings.uiPanelConfigZwaveJsProvisionedUnprovision
        strings.provisionedIncluded = FrontendStrings.uiPanelConfigZwaveJsProvisionedIncluded
        strings.provisionedNotIncluded = FrontendStrings.uiPanelConfigZwaveJsProvisionedNotIncluded
        strings.provisionedConfirmUnprovisionTitle = FrontendStrings
            .uiPanelConfigZwaveJsProvisionedConfirmUnprovisionTitle
        strings.provisionedConfirmUnprovisionText = FrontendStrings
            .uiPanelConfigZwaveJsProvisionedConfirmUnprovisionText
        strings.provisionedConfirmUnprovisionTextIncluded = FrontendStrings
            .uiPanelConfigZwaveJsProvisionedConfirmUnprovisionTextIncluded
        strings.provisionedActive = FrontendStrings.uiPanelConfigZwaveJsProvisionedActive
        strings.provisionedLoadFailed = FrontendStrings.uiPanelConfigZwaveJsProvisionedLoadFailed
        strings.securityClassesNoneTitle = FrontendStrings.uiPanelConfigZwaveJsSecurityClassesNoneTitle
        strings.securityClassesS2UnauthenticatedTitle = FrontendStrings
            .uiPanelConfigZwaveJsSecurityClassesS2UnauthenticatedTitle
        strings.securityClassesS2UnauthenticatedDescription = FrontendStrings
            .uiPanelConfigZwaveJsSecurityClassesS2UnauthenticatedDescription
        strings.securityClassesS2AuthenticatedTitle = FrontendStrings
            .uiPanelConfigZwaveJsSecurityClassesS2AuthenticatedTitle
        strings.securityClassesS2AuthenticatedDescription = FrontendStrings
            .uiPanelConfigZwaveJsSecurityClassesS2AuthenticatedDescription
        strings.securityClassesS2AccessControlTitle = FrontendStrings
            .uiPanelConfigZwaveJsSecurityClassesS2AccessControlTitle
        strings.securityClassesS2AccessControlDescription = FrontendStrings
            .uiPanelConfigZwaveJsSecurityClassesS2AccessControlDescription
        strings.securityClassesS0LegacyTitle = FrontendStrings.uiPanelConfigZwaveJsSecurityClassesS0LegacyTitle
        strings.securityClassesS0LegacyDescription = FrontendStrings
            .uiPanelConfigZwaveJsSecurityClassesS0LegacyDescription
        strings.removeNodeTitle = FrontendStrings.uiPanelConfigZwaveJsRemoveNodeTitle
        strings.removeNodeIntroduction = FrontendStrings.uiPanelConfigZwaveJsRemoveNodeIntroduction
        strings.removeNodeExclusionIntro = FrontendStrings.uiPanelConfigZwaveJsRemoveNodeExclusionIntro
        strings.removeNodeFailedNodeIntro = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigZwaveJsRemoveNodeFailedNodeIntro,
            ["name": $0]
        ) }
        strings.removeNodeMenuExcludeDevice = FrontendStrings.uiPanelConfigZwaveJsRemoveNodeMenuExcludeDevice
        strings.removeNodeMenuRemoveDevice = FrontendStrings.uiPanelConfigZwaveJsRemoveNodeMenuRemoveDevice
        strings.removeNodeStartExclusion = FrontendStrings.uiPanelConfigZwaveJsRemoveNodeStartExclusion
        strings.removeNodeCancelExclusion = FrontendStrings.uiPanelConfigZwaveJsRemoveNodeCancelExclusion
        strings.removeNodeReadyToRemove = FrontendStrings.uiPanelConfigZwaveJsRemoveNodeReadyToRemove
        strings.removeNodeFollowDeviceInstructions = FrontendStrings
            .uiPanelConfigZwaveJsRemoveNodeFollowDeviceInstructions
        strings.removeNodeTriggerDeviceExclusion = FrontendStrings.uiPanelConfigZwaveJsRemoveNodeTriggerDeviceExclusion
        strings.removeNodeRemovingDevice = FrontendStrings.uiPanelConfigZwaveJsRemoveNodeRemovingDevice
        strings.removeNodeExclusionFailed = FrontendStrings.uiPanelConfigZwaveJsRemoveNodeExclusionFailed
        strings.removeNodeExclusionFinished = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigZwaveJsRemoveNodeExclusionFinished,
            ["id": $0]
        ) }
        strings.reinterviewNodeTitle = FrontendStrings.uiPanelConfigZwaveJsReinterviewNodeTitle
        strings.reinterviewNodeIntroduction = FrontendStrings.uiPanelConfigZwaveJsReinterviewNodeIntroduction
        strings.reinterviewNodeBatteryDeviceWarning = FrontendStrings
            .uiPanelConfigZwaveJsReinterviewNodeBatteryDeviceWarning
        strings.reinterviewNodeRunInBackground = FrontendStrings.uiPanelConfigZwaveJsReinterviewNodeRunInBackground
        strings.reinterviewNodeStartReinterview = FrontendStrings.uiPanelConfigZwaveJsReinterviewNodeStartReinterview
        strings.reinterviewNodeInProgress = FrontendStrings.uiPanelConfigZwaveJsReinterviewNodeInProgress
        strings.reinterviewNodeInterviewFailed = FrontendStrings.uiPanelConfigZwaveJsReinterviewNodeInterviewFailed
        strings.reinterviewNodeInterviewComplete = FrontendStrings.uiPanelConfigZwaveJsReinterviewNodeInterviewComplete
        strings.rebuildNetworkRoutesTitle = FrontendStrings.uiPanelConfigZwaveJsRebuildNetworkRoutesTitle
        strings.rebuildNetworkRoutesIntroduction = FrontendStrings.uiPanelConfigZwaveJsRebuildNetworkRoutesIntroduction
        strings.rebuildNetworkRoutesTrafficWarning = FrontendStrings
            .uiPanelConfigZwaveJsRebuildNetworkRoutesTrafficWarning
        strings.rebuildNetworkRoutesStartRebuildingRoutes = FrontendStrings
            .uiPanelConfigZwaveJsRebuildNetworkRoutesStartRebuildingRoutes
        strings.rebuildNetworkRoutesInProgress = FrontendStrings.uiPanelConfigZwaveJsRebuildNetworkRoutesInProgress
        strings.rebuildNetworkRoutesRunInBackground = FrontendStrings
            .uiPanelConfigZwaveJsRebuildNetworkRoutesRunInBackground
        strings.rebuildNetworkRoutesStopRebuildingRoutes = FrontendStrings
            .uiPanelConfigZwaveJsRebuildNetworkRoutesStopRebuildingRoutes
        strings.rebuildNetworkRoutesRebuildingRoutesComplete = FrontendStrings
            .uiPanelConfigZwaveJsRebuildNetworkRoutesRebuildingRoutesComplete
        strings.rebuildNetworkRoutesRebuildingRoutesFailed = FrontendStrings
            .uiPanelConfigZwaveJsRebuildNetworkRoutesRebuildingRoutesFailed
        strings.rebuildNetworkRoutesRebuildingRoutesCancelled = FrontendStrings
            .uiPanelConfigZwaveJsRebuildNetworkRoutesRebuildingRoutesCancelled
        strings.rebuildNetworkRoutesProgressInProgress = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigZwaveJsRebuildNetworkRoutesProgressInProgress,
            ["count": $0]
        ) }
        strings.rebuildNetworkRoutesProgressCompleted = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigZwaveJsRebuildNetworkRoutesProgressCompleted,
            ["count": $0]
        ) }
        strings.rebuildNetworkRoutesProgressFailed = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigZwaveJsRebuildNetworkRoutesProgressFailed,
            ["count": $0]
        ) }
        strings.rebuildNetworkRoutesProgressSkipped = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigZwaveJsRebuildNetworkRoutesProgressSkipped,
            ["count": $0]
        ) }
        strings.rebuildNetworkRoutesDetailsPending = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigZwaveJsRebuildNetworkRoutesDetailsPending,
            ["count": $0]
        ) }
        strings.rebuildNetworkRoutesDetailsDone = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigZwaveJsRebuildNetworkRoutesDetailsDone,
            ["count": $0]
        ) }
        strings.rebuildNetworkRoutesDetailsFailed = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigZwaveJsRebuildNetworkRoutesDetailsFailed,
            ["count": $0]
        ) }
        strings.rebuildNetworkRoutesDetailsSkipped = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigZwaveJsRebuildNetworkRoutesDetailsSkipped,
            ["count": $0]
        ) }
        strings.rebuildNetworkRoutesDetailsNoDevices = FrontendStrings
            .uiPanelConfigZwaveJsRebuildNetworkRoutesDetailsNoDevices
        strings.rebuildNodeRoutesTitle = FrontendStrings.uiPanelConfigZwaveJsRebuildNodeRoutesTitle
        strings.rebuildNodeRoutesIntroduction = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigZwaveJsRebuildNodeRoutesIntroduction,
            ["device": $0]
        ) }
        strings.rebuildNodeRoutesTrafficWarning = FrontendStrings.uiPanelConfigZwaveJsRebuildNodeRoutesTrafficWarning
        strings.rebuildNodeRoutesStartRebuildingRoutes = FrontendStrings
            .uiPanelConfigZwaveJsRebuildNodeRoutesStartRebuildingRoutes
        strings.rebuildNodeRoutesRebuildingRoutesFailed = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigZwaveJsRebuildNodeRoutesRebuildingRoutesFailed,
            ["device": $0]
        ) }
        strings.rebuildNodeRoutesRebuildingRoutesFailedCheckLogs =
            FrontendStrings.uiPanelConfigZwaveJsRebuildNodeRoutesRebuildingRoutesFailedCheckLogs
        strings.rebuildNodeRoutesRebuildingRoutesComplete = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigZwaveJsRebuildNodeRoutesRebuildingRoutesComplete,
            ["device": $0]
        ) }
        strings.rebuildNodeRoutesInProgress = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigZwaveJsRebuildNodeRoutesInProgress,
            ["device": $0]
        ) }
        strings.rebuildNodeRoutesRoutesRebuildInProgress = FrontendStrings
            .uiPanelConfigZwaveJsRebuildNodeRoutesRoutesRebuildInProgress
        strings.refreshNodeValuesTitle = FrontendStrings.uiPanelConfigZwaveJsRefreshNodeValuesTitle
        strings.refreshNodeValuesIntroduction = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigZwaveJsRefreshNodeValuesIntroduction,
            ["device": $0]
        ) }
        strings.refreshNodeValuesValuesToRefresh = FrontendStrings.uiPanelConfigZwaveJsRefreshNodeValuesValuesToRefresh
        strings.refreshNodeValuesAllValues = FrontendStrings.uiPanelConfigZwaveJsRefreshNodeValuesAllValues
        strings.refreshNodeValuesBatteryDeviceWarning = FrontendStrings
            .uiPanelConfigZwaveJsRefreshNodeValuesBatteryDeviceWarning
        strings.refreshNodeValuesStartRefresh = FrontendStrings.uiPanelConfigZwaveJsRefreshNodeValuesStartRefresh
        strings.refreshNodeValuesCapabilitiesFailed = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigZwaveJsRefreshNodeValuesCapabilitiesFailed,
            ["error": $0]
        ) }
        strings.refreshNodeValuesSending = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigZwaveJsRefreshNodeValuesSending,
            ["device": $0]
        ) }
        strings.refreshNodeValuesRefreshFailed = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigZwaveJsRefreshNodeValuesRefreshFailed,
            ["device": $0]
        ) }
        strings.refreshNodeValuesRefreshRequested = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigZwaveJsRefreshNodeValuesRefreshRequested,
            ["device": $0]
        ) }
        strings.updateFirmwareTitle = FrontendStrings.uiPanelConfigZwaveJsUpdateFirmwareTitle
        strings.updateFirmwareWarning = FrontendStrings.uiPanelConfigZwaveJsUpdateFirmwareWarning
        strings.updateFirmwareWarningController = FrontendStrings.uiPanelConfigZwaveJsUpdateFirmwareWarningController
        strings.updateFirmwareIntroduction = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigZwaveJsUpdateFirmwareIntroduction,
            ["device": $0]
        ) }
        strings.updateFirmwareIntroductionController = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigZwaveJsUpdateFirmwareIntroductionController,
            ["device": $0]
        ) }
        strings.updateFirmwareFirmwareTargetIntro = FrontendStrings
            .uiPanelConfigZwaveJsUpdateFirmwareFirmwareTargetIntro
        strings.updateFirmwareFirmwareTarget = FrontendStrings.uiPanelConfigZwaveJsUpdateFirmwareFirmwareTarget
        strings.updateFirmwareUploading = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigZwaveJsUpdateFirmwareUploading,
            ["name": $0]
        ) }
        strings.updateFirmwareDeviceAsleep = FrontendStrings.uiPanelConfigZwaveJsUpdateFirmwareDeviceAsleep
        strings.updateFirmwareUploadFirmware = FrontendStrings.uiPanelConfigZwaveJsUpdateFirmwareUploadFirmware
        strings.updateFirmwareUploadFailed = FrontendStrings.uiPanelConfigZwaveJsUpdateFirmwareUploadFailed
        strings.updateFirmwareBeginUpdate = FrontendStrings.uiPanelConfigZwaveJsUpdateFirmwareBeginUpdate
        strings.updateFirmwareQueued = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigZwaveJsUpdateFirmwareQueued,
            ["device": $0]
        ) }
        strings.updateFirmwareCloseQueued = FrontendStrings.uiPanelConfigZwaveJsUpdateFirmwareCloseQueued
        strings.updateFirmwareAwake = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigZwaveJsUpdateFirmwareAwake,
            ["device": $0]
        ) }
        strings.updateFirmwareClose = FrontendStrings.uiPanelConfigZwaveJsUpdateFirmwareClose
        strings.updateFirmwareInProgress = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigZwaveJsUpdateFirmwareInProgress,
            ["device": $0, "progress": $1]
        ) }
        strings.updateFirmwareAbort = FrontendStrings.uiPanelConfigZwaveJsUpdateFirmwareAbort
        strings.updateFirmwareAbortFailed = FrontendStrings.uiPanelConfigZwaveJsUpdateFirmwareAbortFailed
        strings.updateFirmwareConfirmAbort = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigZwaveJsUpdateFirmwareConfirmAbort,
            ["device": $0]
        ) }
        strings.updateFirmwareFinishedStatusSuccess = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigZwaveJsUpdateFirmwareFinishedStatusSuccess,
            ["device": $0, "message": $1]
        ) }
        strings.updateFirmwareFinishedStatusError = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigZwaveJsUpdateFirmwareFinishedStatusError,
            ["device": $0, "message": $1]
        ) }
        strings.updateFirmwareFinishedStatusTryAgain = FrontendStrings
            .uiPanelConfigZwaveJsUpdateFirmwareFinishedStatusTryAgain
        strings.updateFirmwareFinishedStatusDone = FrontendStrings.uiPanelConfigZwaveJsUpdateFirmwareFinishedStatusDone
        strings.updateFirmwareFinishedStatusDoneController = FrontendStrings
            .uiPanelConfigZwaveJsUpdateFirmwareFinishedStatusDoneController
        strings.updateFirmwareFinishedStatusErrorTimeout = FrontendStrings
            .uiPanelConfigZwaveJsUpdateFirmwareFinishedStatusErrorTimeout
        strings.updateFirmwareFinishedStatusErrorChecksum = FrontendStrings
            .uiPanelConfigZwaveJsUpdateFirmwareFinishedStatusErrorChecksum
        strings.updateFirmwareFinishedStatusErrorTransmissionFailed =
            FrontendStrings.uiPanelConfigZwaveJsUpdateFirmwareFinishedStatusErrorTransmissionFailed
        strings.updateFirmwareFinishedStatusErrorInvalidManufacturerID =
            FrontendStrings.uiPanelConfigZwaveJsUpdateFirmwareFinishedStatusErrorInvalidManufacturerID
        strings.updateFirmwareFinishedStatusErrorInvalidFirmwareID =
            FrontendStrings.uiPanelConfigZwaveJsUpdateFirmwareFinishedStatusErrorInvalidFirmwareID
        strings.updateFirmwareFinishedStatusErrorInvalidFirmwareTarget =
            FrontendStrings.uiPanelConfigZwaveJsUpdateFirmwareFinishedStatusErrorInvalidFirmwareTarget
        strings.updateFirmwareFinishedStatusErrorInvalidHeaderInformation =
            FrontendStrings.uiPanelConfigZwaveJsUpdateFirmwareFinishedStatusErrorInvalidHeaderInformation
        strings.updateFirmwareFinishedStatusErrorInvalidHeaderFormat =
            FrontendStrings.uiPanelConfigZwaveJsUpdateFirmwareFinishedStatusErrorInvalidHeaderFormat
        strings.updateFirmwareFinishedStatusErrorInsufficientMemory =
            FrontendStrings.uiPanelConfigZwaveJsUpdateFirmwareFinishedStatusErrorInsufficientMemory
        strings.updateFirmwareFinishedStatusErrorInvalidHardwareVersion =
            FrontendStrings.uiPanelConfigZwaveJsUpdateFirmwareFinishedStatusErrorInvalidHardwareVersion
        strings.updateFirmwareFinishedStatusOkWaitingForActivation =
            FrontendStrings.uiPanelConfigZwaveJsUpdateFirmwareFinishedStatusOKWaitingForActivation
        strings.updateFirmwareFinishedStatusOkNoRestart = FrontendStrings
            .uiPanelConfigZwaveJsUpdateFirmwareFinishedStatusOKNoRestart
        strings.updateFirmwareFinishedStatusOkRestartPending = FrontendStrings
            .uiPanelConfigZwaveJsUpdateFirmwareFinishedStatusOKRestartPending
        strings.updateFirmwareFinishedStatusErrorRetryLimitReached =
            FrontendStrings.uiPanelConfigZwaveJsUpdateFirmwareFinishedStatusErrorRetryLimitReached
        strings.updateFirmwareFinishedStatusErrorAborted = FrontendStrings
            .uiPanelConfigZwaveJsUpdateFirmwareFinishedStatusErrorAborted
        strings.updateFirmwareFinishedStatusErrorNotSupported = FrontendStrings
            .uiPanelConfigZwaveJsUpdateFirmwareFinishedStatusErrorNotSupported
        strings.updateFirmwareFinishedStatusOk = FrontendStrings.uiPanelConfigZwaveJsUpdateFirmwareFinishedStatusOK
        strings.logsCaption = FrontendStrings.uiPanelConfigZwaveJsLogsCaption
        strings.logsTitle = FrontendStrings.uiPanelConfigZwaveJsLogsTitle
        strings.logsLogLevel = FrontendStrings.uiPanelConfigZwaveJsLogsLogLevel
        strings.logsSubscribedToLogs = FrontendStrings.uiPanelConfigZwaveJsLogsSubscribedToLogs
        strings.logsLogLevelChanged = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigZwaveJsLogsLogLevelChanged,
            ["level": $0]
        ) }
        strings.logsDownloadLogs = FrontendStrings.uiPanelConfigZwaveJsLogsDownloadLogs
        strings.visualizationController = FrontendStrings.uiPanelConfigZwaveJsVisualizationController
        strings.visualizationNode = FrontendStrings.uiPanelConfigZwaveJsVisualizationNode
        strings.visualizationAsleepNode = FrontendStrings.uiPanelConfigZwaveJsVisualizationAsleepNode
        strings.visualizationDeadNode = FrontendStrings.uiPanelConfigZwaveJsVisualizationDeadNode
        strings.visualizationToggleLive = FrontendStrings.uiPanelConfigZwaveJsVisualizationToggleLive
        strings.visualizationNodeId = FrontendStrings.uiPanelConfigZwaveJsVisualizationNodeId
        strings.visualizationManufacturer = FrontendStrings.uiPanelConfigZwaveJsVisualizationManufacturer
        strings.visualizationModel = FrontendStrings.uiPanelConfigZwaveJsVisualizationModel
        strings.visualizationStatus = FrontendStrings.uiPanelConfigZwaveJsVisualizationStatus
        strings.visualizationVersion = FrontendStrings.uiPanelConfigZwaveJsVisualizationVersion
        strings.visualizationDataRate = FrontendStrings.uiPanelConfigZwaveJsVisualizationDataRate
        strings.visualizationArea = FrontendStrings.uiPanelConfigZwaveJsVisualizationArea
        strings.visualizationNeighbor = FrontendStrings.uiPanelConfigZwaveJsVisualizationNeighbor
        strings.visualizationToggleNeighbors = FrontendStrings.uiPanelConfigZwaveJsVisualizationToggleNeighbors
        strings.visualizationNeighborsError = FrontendStrings.uiPanelConfigZwaveJsVisualizationNeighborsError
        strings.nodeStatus0 = Words.nodeStatus0
        strings.nodeStatus1 = Words.nodeStatus1
        strings.nodeStatus2 = Words.nodeStatus2
        strings.nodeStatus3 = Words.nodeStatus3
        strings.nodeStatus4 = Words.nodeStatus4
        strings.protocolDataRate0 = Words.protocolDataRate0
        strings.protocolDataRate1 = Words.protocolDataRate1
        strings.protocolDataRate2 = Words.protocolDataRate2
        strings.protocolDataRate3 = Words.protocolDataRate3
        strings.protocolDataRate4 = Words.protocolDataRate4
        strings.pickerTitle = FrontendStrings.uiPanelConfigZwaveJsPickerTitle
        strings.pickerNoEntries = FrontendStrings.uiPanelConfigZwaveJsPickerNoEntries
        strings.credentialsManage = FrontendStrings.uiPanelConfigZwaveJsCredentialsManage
        strings.credentialsDialogTitle = FrontendStrings.uiPanelConfigZwaveJsCredentialsDialogTitle
        strings.credentialsUsersTitle = FrontendStrings.uiPanelConfigZwaveJsCredentialsUsersTitle
        strings.credentialsUsersAdd = FrontendStrings.uiPanelConfigZwaveJsCredentialsUsersAdd
        strings.credentialsUsersEdit = FrontendStrings.uiPanelConfigZwaveJsCredentialsUsersEdit
        strings.credentialsUsersDelete = FrontendStrings.uiPanelConfigZwaveJsCredentialsUsersDelete
        strings.credentialsUsersDeleteAll = FrontendStrings.uiPanelConfigZwaveJsCredentialsUsersDeleteAll
        strings.credentialsUsersName = FrontendStrings.uiPanelConfigZwaveJsCredentialsUsersName
        strings.credentialsUsersType = FrontendStrings.uiPanelConfigZwaveJsCredentialsUsersType
        strings.credentialsUsersNoUsers = FrontendStrings.uiPanelConfigZwaveJsCredentialsUsersNoUsers
        strings.credentialsUsersUnnamedUser = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigZwaveJsCredentialsUsersUnnamedUser,
            ["index": $0]
        ) }
        strings.credentialsUsersCredentialCount = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigZwaveJsCredentialsUsersCredentialCount,
            ["count": $0]
        ) }
        strings.credentialsUsersUserTypesGeneralLabel = FrontendStrings
            .uiPanelConfigZwaveJsCredentialsUsersUserTypesGeneralLabel
        strings.credentialsUsersUserTypesGeneralDescription = FrontendStrings
            .uiPanelConfigZwaveJsCredentialsUsersUserTypesGeneralDescription
        strings.credentialsUsersUserTypesProgrammingLabel = FrontendStrings
            .uiPanelConfigZwaveJsCredentialsUsersUserTypesProgrammingLabel
        strings.credentialsUsersUserTypesProgrammingDescription = FrontendStrings
            .uiPanelConfigZwaveJsCredentialsUsersUserTypesProgrammingDescription
        strings.credentialsUsersUserTypesNonAccessLabel = FrontendStrings
            .uiPanelConfigZwaveJsCredentialsUsersUserTypesNonAccessLabel
        strings.credentialsUsersUserTypesNonAccessDescription = FrontendStrings
            .uiPanelConfigZwaveJsCredentialsUsersUserTypesNonAccessDescription
        strings.credentialsUsersUserTypesDuressLabel = FrontendStrings
            .uiPanelConfigZwaveJsCredentialsUsersUserTypesDuressLabel
        strings.credentialsUsersUserTypesDuressDescription = FrontendStrings
            .uiPanelConfigZwaveJsCredentialsUsersUserTypesDuressDescription
        strings.credentialsUsersUserTypesDisposableLabel = FrontendStrings
            .uiPanelConfigZwaveJsCredentialsUsersUserTypesDisposableLabel
        strings.credentialsUsersUserTypesDisposableDescription = FrontendStrings
            .uiPanelConfigZwaveJsCredentialsUsersUserTypesDisposableDescription
        strings.credentialsUsersUserTypesExpiringLabel = FrontendStrings
            .uiPanelConfigZwaveJsCredentialsUsersUserTypesExpiringLabel
        strings.credentialsUsersUserTypesExpiringDescription = FrontendStrings
            .uiPanelConfigZwaveJsCredentialsUsersUserTypesExpiringDescription
        strings.credentialsUsersUserTypesRemoteOnlyLabel = FrontendStrings
            .uiPanelConfigZwaveJsCredentialsUsersUserTypesRemoteOnlyLabel
        strings.credentialsUsersUserTypesRemoteOnlyDescription = FrontendStrings
            .uiPanelConfigZwaveJsCredentialsUsersUserTypesRemoteOnlyDescription
        strings.credentialsCredentialTypesPinCode = FrontendStrings
            .uiPanelConfigZwaveJsCredentialsCredentialTypesPinCode
        strings.credentialsCredentialTypesPassword = FrontendStrings
            .uiPanelConfigZwaveJsCredentialsCredentialTypesPassword
        strings.credentialsCredentialDataType = FrontendStrings.uiPanelConfigZwaveJsCredentialsCredentialDataType
        strings.credentialsCredentialDataPinCode = FrontendStrings.uiPanelConfigZwaveJsCredentialsCredentialDataPinCode
        strings.credentialsCredentialDataPassword = FrontendStrings
            .uiPanelConfigZwaveJsCredentialsCredentialDataPassword
        strings.credentialsCredentialDataPlaceholder = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigZwaveJsCredentialsCredentialDataPlaceholder,
            ["min": $0, "max": $1]
        ) }
        strings.credentialsCredentialDataPlaceholderPin = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigZwaveJsCredentialsCredentialDataPlaceholderPin,
            ["min": $0, "max": $1]
        ) }
        strings.credentialsErrorsLoadFailed = FrontendStrings.uiPanelConfigZwaveJsCredentialsErrorsLoadFailed
        strings.credentialsErrorsSaveFailed = FrontendStrings.uiPanelConfigZwaveJsCredentialsErrorsSaveFailed
        strings.credentialsErrorsEmptyResponse = FrontendStrings.uiPanelConfigZwaveJsCredentialsErrorsEmptyResponse
        strings.credentialsErrorsNoUserManagement = FrontendStrings
            .uiPanelConfigZwaveJsCredentialsErrorsNoUserManagement
        strings.credentialsErrorsNoCompatibleCredentialTypes = FrontendStrings
            .uiPanelConfigZwaveJsCredentialsErrorsNoCompatibleCredentialTypes
        strings.credentialsErrorsNoCompatibleUserTypes = FrontendStrings
            .uiPanelConfigZwaveJsCredentialsErrorsNoCompatibleUserTypes
        strings.credentialsErrorsNameRequired = FrontendStrings.uiPanelConfigZwaveJsCredentialsErrorsNameRequired
        strings.credentialsErrorsCredentialRequired = FrontendStrings
            .uiPanelConfigZwaveJsCredentialsErrorsCredentialRequired
        strings.credentialsErrorsCredentialLength = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigZwaveJsCredentialsErrorsCredentialLength,
            ["min": $0, "max": $1]
        ) }
        strings.credentialsErrorsPinDigitsOnly = FrontendStrings.uiPanelConfigZwaveJsCredentialsErrorsPinDigitsOnly
        strings.credentialsErrorsAddUserFailed = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigZwaveJsCredentialsErrorsAddUserFailed,
            ["message": $0]
        ) }
        strings.credentialsConfirmDeleteUser = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigZwaveJsCredentialsConfirmDeleteUser,
            ["name": $0]
        ) }
        strings.credentialsConfirmDeleteAllUsers = FrontendStrings.uiPanelConfigZwaveJsCredentialsConfirmDeleteAllUsers
        strings.entryStateLoaded = FrontendStrings.uiPanelConfigIntegrationsConfigEntryStateLoaded
        strings.entryStateSetupError = FrontendStrings.uiPanelConfigIntegrationsConfigEntryStateSetupError
        strings.entryStateMigrationError = FrontendStrings.uiPanelConfigIntegrationsConfigEntryStateMigrationError
        strings.entryStateSetupRetry = FrontendStrings.uiPanelConfigIntegrationsConfigEntryStateSetupRetry
        strings.entryStateNotLoaded = FrontendStrings.uiPanelConfigIntegrationsConfigEntryStateNotLoaded
        strings.entryStateFailedUnload = FrontendStrings.uiPanelConfigIntegrationsConfigEntryStateFailedUnload
        strings.entryStateSetupInProgress = FrontendStrings.uiPanelConfigIntegrationsConfigEntryStateSetupInProgress
        strings.entryStateUnloadInProgress = FrontendStrings.uiPanelConfigIntegrationsConfigEntryStateUnloadInProgress
        return strings
    }
}
