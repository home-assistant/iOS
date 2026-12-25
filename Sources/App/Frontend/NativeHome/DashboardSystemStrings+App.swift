import HADashboardPanelsKit
import Shared

extension DashboardSystemStrings {
    /// The system pages' and developer tools' words in the user's language, from the app's
    /// translations.
    static var app: DashboardSystemStrings {
        var strings = DashboardSystemStrings()
        strings.aboutBug = L10n.NativeHome.System.aboutBug
        strings.aboutChangeLog = L10n.NativeHome.System.aboutChangeLog
        strings.aboutCompanionApp = L10n.NativeHome.System.aboutCompanionApp
        strings.aboutDevelopedBy = L10n.NativeHome.System.aboutDevelopedBy
        strings.aboutFeature = L10n.NativeHome.System.aboutFeature
        strings.aboutFrontend = L10n.NativeHome.System.aboutFrontend
        strings.aboutHelp = L10n.NativeHome.System.aboutHelp
        strings.aboutInstallationMethod = L10n.NativeHome.System.aboutInstallationMethod
        strings.aboutLicense = L10n.NativeHome.System.aboutLicense
        strings.aboutLicenseLink = L10n.NativeHome.System.aboutLicenseLink
        strings.aboutMerch = L10n.NativeHome.System.aboutMerch
        strings.aboutProudPartOf = L10n.NativeHome.System.aboutProudPartOf
        strings.aboutThanks = L10n.NativeHome.System.aboutThanks
        strings.aboutTitle = L10n.NativeHome.System.aboutTitle
        strings.actionsAcceptsTarget = L10n.NativeHome.System.actionsAcceptsTarget
        strings.actionsAction = L10n.NativeHome.System.actionsAction
        strings.actionsDescription = L10n.NativeHome.System.actionsDescription
        strings.actionsInvalidYAML = L10n.NativeHome.System.actionsInvalidYaml
        strings.actionsPerform = L10n.NativeHome.System.actionsPerform
        strings.actionsResponse = L10n.NativeHome.System.actionsResponse
        strings.aiDescription = L10n.NativeHome.System.aiDescription
        strings.aiTitle = L10n.NativeHome.System.aiTitle
        strings.analyticsBase = L10n.NativeHome.System.analyticsBase
        strings.analyticsBaseDescription = L10n.NativeHome.System.analyticsBaseDescription
        strings.analyticsDescription = L10n.NativeHome.System.analyticsDescription
        strings.analyticsDiagnostics = L10n.NativeHome.System.analyticsDiagnostics
        strings.analyticsDiagnosticsDescription = L10n.NativeHome.System.analyticsDiagnosticsDescription
        strings.analyticsHeader = L10n.NativeHome.System.analyticsHeader
        strings.analyticsIntro = L10n.NativeHome.System.analyticsIntro
        strings.analyticsLearnMore = L10n.NativeHome.System.analyticsLearnMore
        strings.analyticsNeedBase = L10n.NativeHome.System.analyticsNeedBase
        strings.analyticsStatistics = L10n.NativeHome.System.analyticsStatistics
        strings.analyticsStatisticsDescription = L10n.NativeHome.System.analyticsStatisticsDescription
        strings.analyticsTitle = L10n.NativeHome.System.analyticsTitle
        strings.analyticsUsage = L10n.NativeHome.System.analyticsUsage
        strings.analyticsUsageDescription = L10n.NativeHome.System.analyticsUsageDescription
        strings.assistDescription = L10n.NativeHome.System.assistDescription
        strings.assistIntent = L10n.NativeHome.System.assistIntent
        strings.assistNoMatch = L10n.NativeHome.System.assistNoMatch
        strings.assistParse = L10n.NativeHome.System.assistParse
        strings.assistSentences = L10n.NativeHome.System.assistSentences
        strings.assistTitle = L10n.NativeHome.System.assistTitle
        strings.backupApps = L10n.NativeHome.System.backupApps
        strings.backupAutomatic = L10n.NativeHome.System.backupAutomatic
        strings.backupAutomaticDescription = L10n.NativeHome.System.backupAutomaticDescription
        strings.backupCreated = L10n.NativeHome.System.backupCreated
        strings.backupDetailsTitle = L10n.NativeHome.System.backupDetailsTitle
        strings.backupEncrypted = L10n.NativeHome.System.backupEncrypted
        strings.backupFailed = L10n.NativeHome.System.backupFailed
        strings.backupFailedDescription = { L10n.NativeHome.System.backupFailedDescription($0) }
        strings.backupFailedHeading = L10n.NativeHome.System.backupFailedHeading
        strings.backupLastSuccessful = { time, count in
            count == 1
                ? L10n.NativeHome.System.BackupLastSuccessful.one(time, count)
                : L10n.NativeHome.System.BackupLastSuccessful.other(time, count)
        }
        strings.backupLocalApps = L10n.NativeHome.System.backupLocalApps
        strings.backupLocations = L10n.NativeHome.System.backupLocations
        strings.backupManual = L10n.NativeHome.System.backupManual
        strings.backupMedia = L10n.NativeHome.System.backupMedia
        strings.backupMyBackups = L10n.NativeHome.System.backupMyBackups
        strings.backupNextAutomatic = { L10n.NativeHome.System.backupNextAutomatic($0, $1) }
        strings.backupNoAutomatic = L10n.NativeHome.System.backupNoAutomatic
        strings.backupNoBackupDescription = L10n.NativeHome.System.backupNoBackupDescription
        strings.backupNoBackupHeading = L10n.NativeHome.System.backupNoBackupHeading
        strings.backupNow = L10n.NativeHome.System.backupNow
        strings.backupSSL = L10n.NativeHome.System.backupSsl
        strings.backupSettings = L10n.NativeHome.System.backupSettings
        strings.backupSettingsAndHistory = L10n.NativeHome.System.backupSettingsAndHistory
        strings.backupShareFolder = L10n.NativeHome.System.backupShareFolder
        strings.backupSize = L10n.NativeHome.System.backupSize
        strings.backupSuccessHeading = L10n.NativeHome.System.backupSuccessHeading
        strings.backupThisSystem = L10n.NativeHome.System.backupThisSystem
        strings.backupToday = L10n.NativeHome.System.backupToday
        strings.backupTomorrow = L10n.NativeHome.System.backupTomorrow
        strings.backupType = L10n.NativeHome.System.backupType
        strings.backupTypeAutomatic = L10n.NativeHome.System.backupTypeAutomatic
        strings.backupTypeManual = L10n.NativeHome.System.backupTypeManual
        strings.backupUnencrypted = L10n.NativeHome.System.backupUnencrypted
        strings.backupsDescription = { L10n.NativeHome.System.backupsDescription($0) }
        strings.backupsDescriptionNoBackup = L10n.NativeHome.System.backupsDescriptionNoBackup
        strings.backupsTitle = L10n.NativeHome.System.backupsTitle
        strings.copied = L10n.NativeHome.System.copied
        strings.dashboardsAdd = L10n.NativeHome.System.dashboardsAdd
        strings.dashboardsAdminOnly = L10n.NativeHome.System.dashboardsAdminOnly
        strings.dashboardsBuiltIn = L10n.NativeHome.System.dashboardsBuiltIn
        strings.dashboardsInSidebar = L10n.NativeHome.System.dashboardsInSidebar
        strings.dashboardsPanelTitles = [
            "home": L10n.NativeHome.System.DashboardsPanel.home,
            "light": L10n.NativeHome.System.DashboardsPanel.light,
            "security": L10n.NativeHome.System.DashboardsPanel.security,
            "climate": L10n.NativeHome.System.DashboardsPanel.climate,
            "energy": L10n.NativeHome.System.DashboardsPanel.energy,
            "maintenance": L10n.NativeHome.System.DashboardsPanel.maintenance,
        ]
        strings.dashboardsTitle = L10n.NativeHome.System.dashboardsTitle
        strings.dashboardsUserCreated = L10n.NativeHome.System.dashboardsUserCreated
        strings.dashboardsYAML = L10n.NativeHome.System.dashboardsYaml
        strings.databaseAnalyzing = L10n.NativeHome.System.databaseAnalyzing
        strings.databaseAsOf = { L10n.NativeHome.System.databaseAsOf($0) }
        strings.databaseCalculate = L10n.NativeHome.System.databaseCalculate
        strings.databaseDescription = L10n.NativeHome.System.databaseDescription
        strings.databaseRecalculate = L10n.NativeHome.System.databaseRecalculate
        strings.databaseSize = L10n.NativeHome.System.databaseSize
        strings.databaseTitle = L10n.NativeHome.System.databaseTitle
        strings.databaseUnknown = L10n.NativeHome.System.databaseUnknown
        strings.databaseUnusedSpace = L10n.NativeHome.System.databaseUnusedSpace
        strings.databaseWAL = { L10n.NativeHome.System.databaseWal($0) }
        strings.energyBattery = L10n.NativeHome.System.energyBattery
        strings.energyDevices = L10n.NativeHome.System.energyDevices
        strings.energyFromGrid = L10n.NativeHome.System.energyFromGrid
        strings.energyGas = L10n.NativeHome.System.energyGas
        strings.energyGasDescription = L10n.NativeHome.System.energyGasDescription
        strings.energyGasDevices = L10n.NativeHome.System.energyGasDevices
        strings.energyGrid = L10n.NativeHome.System.energyGrid
        strings.energyIntoBattery = L10n.NativeHome.System.energyIntoBattery
        strings.energyNewDeviceInfo = L10n.NativeHome.System.energyNewDeviceInfo
        strings.energyOutOfBattery = L10n.NativeHome.System.energyOutOfBattery
        strings.energySolar = L10n.NativeHome.System.energySolar
        strings.energySolarDescription = L10n.NativeHome.System.energySolarDescription
        strings.energyTitle = L10n.NativeHome.System.energyTitle
        strings.energyToGrid = L10n.NativeHome.System.energyToGrid
        strings.energyWater = L10n.NativeHome.System.energyWater
        strings.energyWaterDescription = L10n.NativeHome.System.energyWaterDescription
        strings.energyWaterDevices = L10n.NativeHome.System.energyWaterDevices
        strings.entityIdFormatDescription = L10n.NativeHome.System.entityIdFormatDescription
        strings.entityIdFormatTitle = L10n.NativeHome.System.entityIdFormatTitle
        strings.eventsClear = L10n.NativeHome.System.eventsClear
        strings.eventsData = L10n.NativeHome.System.eventsData
        strings.eventsDescription = L10n.NativeHome.System.eventsDescription
        strings.eventsEventFired = { L10n.NativeHome.System.eventsEventFired($0, $1) }
        strings.eventsFire = L10n.NativeHome.System.eventsFire
        strings.eventsFired = { L10n.NativeHome.System.eventsFired($0) }
        strings.eventsListen = L10n.NativeHome.System.eventsListen
        strings.eventsStartListening = L10n.NativeHome.System.eventsStartListening
        strings.eventsStopListening = L10n.NativeHome.System.eventsStopListening
        strings.eventsSubscribePrompt = L10n.NativeHome.System.eventsSubscribePrompt
        strings.eventsSubscribeTo = L10n.NativeHome.System.eventsSubscribeTo
        strings.eventsType = L10n.NativeHome.System.eventsType
        strings.failedToLoad = L10n.NativeHome.System.failedToLoad
        strings.generalCountry = L10n.NativeHome.System.generalCountry
        strings.generalCurrency = L10n.NativeHome.System.generalCurrency
        strings.generalDescription = L10n.NativeHome.System.generalDescription
        strings.generalEditLocationDescription = L10n.NativeHome.System.generalEditLocationDescription
        strings.generalEditRequiresStorage = L10n.NativeHome.System.generalEditRequiresStorage
        strings.generalElevation = L10n.NativeHome.System.generalElevation
        strings.generalElevationMeters = L10n.NativeHome.System.generalElevationMeters
        strings.generalHomeName = L10n.NativeHome.System.generalHomeName
        strings.generalLanguage = L10n.NativeHome.System.generalLanguage
        strings.generalLatitude = L10n.NativeHome.System.generalLatitude
        strings.generalLocation = L10n.NativeHome.System.generalLocation
        strings.generalLongitude = L10n.NativeHome.System.generalLongitude
        strings.generalMetricExample = L10n.NativeHome.System.generalMetricExample
        strings.generalName = L10n.NativeHome.System.generalName
        strings.generalRegion = L10n.NativeHome.System.generalRegion
        strings.generalSave = L10n.NativeHome.System.generalSave
        strings.generalTimeZone = L10n.NativeHome.System.generalTimeZone
        strings.generalTitle = L10n.NativeHome.System.generalTitle
        strings.generalUSCustomaryExample = L10n.NativeHome.System.generalUsCustomaryExample
        strings.generalUnitSystem = L10n.NativeHome.System.generalUnitSystem
        strings.generalUnitSystemMetric = L10n.NativeHome.System.generalUnitSystemMetric
        strings.generalUnitSystemUSCustomary = L10n.NativeHome.System.generalUnitSystemUsCustomary
        strings.hardwareAttributes = L10n.NativeHome.System.hardwareAttributes
        strings.hardwareDescription = L10n.NativeHome.System.hardwareDescription
        strings.hardwareDevicePath = L10n.NativeHome.System.hardwareDevicePath
        strings.hardwareDocumentation = L10n.NativeHome.System.hardwareDocumentation
        strings.hardwareDocumentationDescription = L10n.NativeHome.System.hardwareDocumentationDescription
        strings.hardwareGeneric = L10n.NativeHome.System.hardwareGeneric
        strings.hardwareId = L10n.NativeHome.System.hardwareId
        strings.hardwareName = L10n.NativeHome.System.hardwareName
        strings.hardwareSearch = L10n.NativeHome.System.hardwareSearch
        strings.hardwareSubsystem = L10n.NativeHome.System.hardwareSubsystem
        strings.hardwareSystemHardware = L10n.NativeHome.System.hardwareSystemHardware
        strings.hardwareTitle = L10n.NativeHome.System.hardwareTitle
        strings.labsDescription = L10n.NativeHome.System.labsDescription
        strings.labsTitle = L10n.NativeHome.System.labsTitle
        strings.loading = L10n.NativeHome.System.loading
        strings.logsClear = L10n.NativeHome.System.logsClear
        strings.logsCopy = L10n.NativeHome.System.logsCopy
        strings.logsCustomIntegration = L10n.NativeHome.System.logsCustomIntegration
        strings.logsDescription = L10n.NativeHome.System.logsDescription
        strings.logsDetails = { L10n.NativeHome.System.logsDetails($0) }
        strings.logsErrorFromCustomIntegration = L10n.NativeHome.System.logsErrorFromCustomIntegration
        strings.logsFirstOccurred = L10n.NativeHome.System.logsFirstOccurred
        strings.logsIntegration = L10n.NativeHome.System.logsIntegration
        strings.logsLastLogged = L10n.NativeHome.System.logsLastLogged
        strings.logsLevelCritical = L10n.NativeHome.System.logsLevelCritical
        strings.logsLevelDebug = L10n.NativeHome.System.logsLevelDebug
        strings.logsLevelError = L10n.NativeHome.System.logsLevelError
        strings.logsLevelFilter = L10n.NativeHome.System.logsLevelFilter
        strings.logsLevelInfo = L10n.NativeHome.System.logsLevelInfo
        strings.logsLevelWarning = L10n.NativeHome.System.logsLevelWarning
        strings.logsLoadingLog = L10n.NativeHome.System.logsLoadingLog
        strings.logsLogger = L10n.NativeHome.System.logsLogger
        strings.logsMultipleMessages = { L10n.NativeHome.System.logsMultipleMessages($0, $1) }
        strings.logsNoIssues = L10n.NativeHome.System.logsNoIssues
        strings.logsOccurrences = { count in
            count == 1
                ? L10n.NativeHome.System.LogsOccurrences.one(count)
                : L10n.NativeHome.System.LogsOccurrences.other(count)
        }
        strings.logsSearch = L10n.NativeHome.System.logsSearch
        strings.logsShowRaw = L10n.NativeHome.System.logsShowRaw
        strings.logsSource = L10n.NativeHome.System.logsSource
        strings.logsTitle = L10n.NativeHome.System.logsTitle
        strings.networkAdapter = L10n.NativeHome.System.networkAdapter
        strings.networkAdapterInfo = L10n.NativeHome.System.networkAdapterInfo
        strings.networkAutoConfigure = L10n.NativeHome.System.networkAutoConfigure
        strings.networkAutomatic = L10n.NativeHome.System.networkAutomatic
        strings.networkDHCP = L10n.NativeHome.System.networkDhcp
        strings.networkDHCPInfo = L10n.NativeHome.System.networkDhcpInfo
        strings.networkDescription = { L10n.NativeHome.System.networkDescription($0) }
        strings.networkDetected = L10n.NativeHome.System.networkDetected
        strings.networkDisabled = L10n.NativeHome.System.networkDisabled
        strings.networkDiscoveryDescription = L10n.NativeHome.System.networkDiscoveryDescription
        strings.networkDiscoveryTitle = L10n.NativeHome.System.networkDiscoveryTitle
        strings.networkEnabled = L10n.NativeHome.System.networkEnabled
        strings.networkExternalURL = L10n.NativeHome.System.networkExternalUrl
        strings.networkIPInformation = L10n.NativeHome.System.networkIpInformation
        strings.networkInternalURL = L10n.NativeHome.System.networkInternalUrl
        strings.networkSSDP = L10n.NativeHome.System.networkSsdp
        strings.networkSSDPInfo = L10n.NativeHome.System.networkSsdpInfo
        strings.networkTitle = L10n.NativeHome.System.networkTitle
        strings.networkURLTitle = L10n.NativeHome.System.networkUrlTitle
        strings.networkUseCloud = L10n.NativeHome.System.networkUseCloud
        strings.networkZeroconf = L10n.NativeHome.System.networkZeroconf
        strings.networkZeroconfInfo = L10n.NativeHome.System.networkZeroconfInfo
        strings.refresh = L10n.NativeHome.System.refresh
        strings.repairsDescription = L10n.NativeHome.System.repairsDescription
        strings.repairsTitle = L10n.NativeHome.System.repairsTitle
        strings.restartConfirmAction = L10n.NativeHome.System.restartConfirmAction
        strings.restartConfirmDescription = L10n.NativeHome.System.restartConfirmDescription
        strings.restartConfirmTitle = L10n.NativeHome.System.restartConfirmTitle
        strings.restartDescription = L10n.NativeHome.System.restartDescription
        strings.restartHomeAssistant = L10n.NativeHome.System.restartHomeAssistant
        strings.restartQuickReload = L10n.NativeHome.System.restartQuickReload
        strings.restartQuickReloadDescription = L10n.NativeHome.System.restartQuickReloadDescription
        strings.search = L10n.NativeHome.System.search
        strings.statesAttributes = L10n.NativeHome.System.statesAttributes
        strings.statesCopyId = L10n.NativeHome.System.statesCopyId
        strings.statesEntity = L10n.NativeHome.System.statesEntity
        strings.statesFilter = L10n.NativeHome.System.statesFilter
        strings.statesLastChanged = L10n.NativeHome.System.statesLastChanged
        strings.statesLastUpdated = L10n.NativeHome.System.statesLastUpdated
        strings.statesMoreInfo = L10n.NativeHome.System.statesMoreInfo
        strings.statesNoEntities = L10n.NativeHome.System.statesNoEntities
        strings.statesState = L10n.NativeHome.System.statesState
        strings.statisticsId = L10n.NativeHome.System.statisticsId
        strings.statisticsIssue = L10n.NativeHome.System.statisticsIssue
        strings.statisticsIssues = [
            "units_changed": L10n.NativeHome.System.StatisticsIssue.unitsChanged,
            "mean_type_changed": L10n.NativeHome.System.StatisticsIssue.meanTypeChanged,
            "state_class_removed": L10n.NativeHome.System.StatisticsIssue.stateClassRemoved,
            "entity_not_recorded": L10n.NativeHome.System.StatisticsIssue.entityNotRecorded,
            "entity_no_longer_recorded": L10n.NativeHome.System.StatisticsIssue.entityNoLongerRecorded,
            "no_state": L10n.NativeHome.System.StatisticsIssue.noState,
        ]
        strings.statisticsNoIssue = L10n.NativeHome.System.statisticsNoIssue
        strings.statisticsNone = L10n.NativeHome.System.statisticsNone
        strings.statisticsSource = L10n.NativeHome.System.statisticsSource
        strings.statisticsUnit = L10n.NativeHome.System.statisticsUnit
        strings.storageDescription = { L10n.NativeHome.System.storageDescription($0, $1) }
        strings.storageDetailed = { L10n.NativeHome.System.storageDetailed($0, $1) }
        strings.storageFree = L10n.NativeHome.System.storageFree
        strings.storageLifetime = L10n.NativeHome.System.storageLifetime
        strings.storageLifetimeDescription = { L10n.NativeHome.System.storageLifetimeDescription($0) }
        strings.storageLifetimeInfo = L10n.NativeHome.System.storageLifetimeInfo
        strings.storageTitle = L10n.NativeHome.System.storageTitle
        strings.storageUsed = L10n.NativeHome.System.storageUsed
        strings.storageUsedSpace = L10n.NativeHome.System.storageUsedSpace
        strings.summaryRepairs = { count in
            count == 1
                ? L10n.NativeHome.System.SummaryRepairs.one(count)
                : L10n.NativeHome.System.SummaryRepairs.other(count)
        }
        strings.summaryShowAllRepairs = L10n.NativeHome.System.summaryShowAllRepairs
        strings.summaryShowAllUpdates = L10n.NativeHome.System.summaryShowAllUpdates
        strings.summaryUpdates = { count in
            count == 1
                ? L10n.NativeHome.System.SummaryUpdates.one(count)
                : L10n.NativeHome.System.SummaryUpdates.other(count)
        }
        strings.systemTitle = L10n.NativeHome.System.systemTitle
        strings.templateDescription = L10n.NativeHome.System.templateDescription
        strings.templateEditor = L10n.NativeHome.System.templateEditor
        strings.templateReset = L10n.NativeHome.System.templateReset
        strings.templateResult = L10n.NativeHome.System.templateResult
        strings.templateResultPlaceholder = L10n.NativeHome.System.templateResultPlaceholder
        strings.templateResultType = L10n.NativeHome.System.templateResultType
        strings.toolsActionHistory = L10n.NativeHome.System.toolsActionHistory
        strings.toolsActions = L10n.NativeHome.System.toolsActions
        strings.toolsAssist = L10n.NativeHome.System.toolsAssist
        strings.toolsDebugConsole = L10n.NativeHome.System.toolsDebugConsole
        strings.toolsEvents = L10n.NativeHome.System.toolsEvents
        strings.toolsStates = L10n.NativeHome.System.toolsStates
        strings.toolsStatistics = L10n.NativeHome.System.toolsStatistics
        strings.toolsTemplate = L10n.NativeHome.System.toolsTemplate
        strings.toolsTitle = L10n.NativeHome.System.toolsTitle
        strings.toolsYAML = L10n.NativeHome.System.toolsYaml
        strings.updatesDescription = L10n.NativeHome.System.updatesDescription
        strings.updatesTitle = L10n.NativeHome.System.updatesTitle
        strings.voiceAddAssistant = L10n.NativeHome.System.voiceAddAssistant
        strings.voiceAssistants = L10n.NativeHome.System.voiceAssistants
        strings.voiceConversationAgent = L10n.NativeHome.System.voiceConversationAgent
        strings.voiceConversationDescription = L10n.NativeHome.System.voiceConversationDescription
        strings.voiceExpose = L10n.NativeHome.System.voiceExpose
        strings.voiceExposedEntities = { count in
            count == 1
                ? L10n.NativeHome.System.VoiceExposedEntities.one(count)
                : L10n.NativeHome.System.VoiceExposedEntities.other(count)
        }
        strings.voiceLanguage = L10n.NativeHome.System.voiceLanguage
        strings.voiceName = L10n.NativeHome.System.voiceName
        strings.voicePreferred = L10n.NativeHome.System.voicePreferred
        strings.voiceSpeechToText = L10n.NativeHome.System.voiceSpeechToText
        strings.voiceTextToSpeech = L10n.NativeHome.System.voiceTextToSpeech
        strings.voiceTitle = L10n.NativeHome.System.voiceTitle
        strings.voiceWakeWord = L10n.NativeHome.System.voiceWakeWord
        strings.yamlCheckConfig = L10n.NativeHome.System.yamlCheckConfig
        strings.yamlCheckHeading = L10n.NativeHome.System.yamlCheckHeading
        strings.yamlCheckIntroduction = L10n.NativeHome.System.yamlCheckIntroduction
        strings.yamlErrors = L10n.NativeHome.System.yamlErrors
        strings.yamlInvalid = L10n.NativeHome.System.yamlInvalid
        strings.yamlReloadAll = L10n.NativeHome.System.yamlReloadAll
        strings.yamlReloadCore = L10n.NativeHome.System.yamlReloadCore
        strings.yamlReloadHeading = L10n.NativeHome.System.yamlReloadHeading
        strings.yamlReloadIntroduction = L10n.NativeHome.System.yamlReloadIntroduction
        strings.yamlReloadNames = [
            "group": L10n.NativeHome.System.YamlReload.group,
            "automation": L10n.NativeHome.System.YamlReload.automation,
            "script": L10n.NativeHome.System.YamlReload.script,
            "scene": L10n.NativeHome.System.YamlReload.scene,
            "person": L10n.NativeHome.System.YamlReload.person,
            "zone": L10n.NativeHome.System.YamlReload.zone,
            "input_boolean": L10n.NativeHome.System.YamlReload.inputBoolean,
            "input_button": L10n.NativeHome.System.YamlReload.inputButton,
            "input_text": L10n.NativeHome.System.YamlReload.inputText,
            "input_number": L10n.NativeHome.System.YamlReload.inputNumber,
            "input_datetime": L10n.NativeHome.System.YamlReload.inputDatetime,
            "input_select": L10n.NativeHome.System.YamlReload.inputSelect,
            "template": L10n.NativeHome.System.YamlReload.template,
            "universal": L10n.NativeHome.System.YamlReload.universal,
            "rest": L10n.NativeHome.System.YamlReload.rest,
            "command_line": L10n.NativeHome.System.YamlReload.commandLine,
            "filter": L10n.NativeHome.System.YamlReload.filter,
            "statistics": L10n.NativeHome.System.YamlReload.statistics,
            "generic": L10n.NativeHome.System.YamlReload.generic,
            "generic_thermostat": L10n.NativeHome.System.YamlReload.genericThermostat,
            "homekit": L10n.NativeHome.System.YamlReload.homekit,
            "min_max": L10n.NativeHome.System.YamlReload.minMax,
            "history_stats": L10n.NativeHome.System.YamlReload.historyStats,
            "trend": L10n.NativeHome.System.YamlReload.trend,
            "ping": L10n.NativeHome.System.YamlReload.ping,
            "filesize": L10n.NativeHome.System.YamlReload.filesize,
            "telegram": L10n.NativeHome.System.YamlReload.telegram,
            "smtp": L10n.NativeHome.System.YamlReload.smtp,
            "mqtt": L10n.NativeHome.System.YamlReload.mqtt,
            "rpi_gpio": L10n.NativeHome.System.YamlReload.rpiGpio,
            "timer": L10n.NativeHome.System.YamlReload.timer,
            "themes": L10n.NativeHome.System.YamlReload.themes,
        ]
        strings.yamlValid = L10n.NativeHome.System.yamlValid
        strings.yamlWarnings = L10n.NativeHome.System.yamlWarnings
        strings.assistLanguage = L10n.NativeHome.System.assistLanguage
        strings.assistDownload = L10n.NativeHome.System.assistDownload
        strings.assistClear = L10n.NativeHome.System.assistClear
        strings.eventsDocumentation = L10n.NativeHome.System.eventsDocumentation
        strings.eventsActiveListeners = L10n.NativeHome.System.eventsActiveListeners
        strings
            .eventsListenerCount = {
                $0 == 1 ? L10n.NativeHome.System.EventsListenerCount.one($0) : L10n.NativeHome.System
                    .EventsListenerCount
                    .other($0)
            }
        strings.eventsListeningTo = L10n.NativeHome.System.eventsListeningTo
        strings.eventsFilter = L10n.NativeHome.System.eventsFilter
        strings.eventsFilterHelper = L10n.NativeHome.System.eventsFilterHelper
        strings.eventsFilterIgnored = { L10n.NativeHome.System.eventsFilterIgnored($0) }
        strings.eventsWaiting = L10n.NativeHome.System.eventsWaiting
        strings.eventsBufferDisclaimer = { L10n.NativeHome.System.eventsBufferDisclaimer($0) }
        strings.actionsUIMode = L10n.NativeHome.System.actionsUiMode
        strings.actionsYAMLMode = L10n.NativeHome.System.actionsYamlMode
        strings.actionsNoTemplates = L10n.NativeHome.System.actionsNoTemplates
        strings.actionsAllParameters = L10n.NativeHome.System.actionsAllParameters
        strings.actionsYAMLParameters = L10n.NativeHome.System.actionsYamlParameters
        strings.actionsFillExamples = L10n.NativeHome.System.actionsFillExamples
        strings.actionsCopyTemplate = L10n.NativeHome.System.actionsCopyTemplate
        strings.actionsIntegrationDocumentation = L10n.NativeHome.System.actionsIntegrationDocumentation
        strings.actionsFailed = { L10n.NativeHome.System.actionsFailed($0) }
        strings.actionsNoAction = L10n.NativeHome.System.actionsNoAction
        strings.actionsInvalidAction = L10n.NativeHome.System.actionsInvalidAction
        strings.actionsNoTarget = L10n.NativeHome.System.actionsNoTarget
        strings.actionsMissingField = { L10n.NativeHome.System.actionsMissingField($0) }
        strings.actionsYAMLNoAction = L10n.NativeHome.System.actionsYamlNoAction
        strings.actionsYAMLInvalidAction = L10n.NativeHome.System.actionsYamlInvalidAction
        strings.actionsYAMLNoTarget = L10n.NativeHome.System.actionsYamlNoTarget
        strings.actionsYAMLMissingField = { L10n.NativeHome.System.actionsYamlMissingField($0) }
        return strings
    }
}
