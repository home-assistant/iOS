import HADashboardPanelsKit
import Shared

extension DashboardPanelStrings {
    /// The pages' words in the user's language, from the app's translations.
    static var app: DashboardPanelStrings {
        var strings = DashboardPanelStrings()
        strings.config = .app
        strings.flow = .app
        strings.startup = .app
        strings.calendarAddEvent = FrontendStrings.uiComponentsCalendarEventAdd
        strings.calendarAllDay = FrontendStrings.uiComponentsCalendarEventAllDay
        strings.calendarCalendar = FrontendStrings.panelCalendar
        strings.calendarCalendars = FrontendStrings.uiComponentsCalendarMyCalendars
        strings.calendarDeleteEvent = FrontendStrings.uiComponentsCalendarEventConfirmDeleteDelete
        strings.calendarDeletePrompt = FrontendStrings.uiComponentsCalendarEventConfirmDeletePrompt
        strings.calendarDescription = FrontendStrings.uiComponentsCalendarEventDescription
        strings.calendarEditEvent = FrontendStrings.uiComponentsCalendarEventEdit
        strings.calendarEnd = FrontendStrings.uiComponentsCalendarEventEnd
        strings.calendarLocation = FrontendStrings.uiComponentsCalendarEventLocation
        strings.calendarNoCalendars = L10n.NativeHome.Calendar.noCalendars
        strings.calendarNoEvents = L10n.NativeHome.Calendar.noEvents
        strings.calendarRecurringDeletePrompt = FrontendStrings.uiComponentsCalendarEventConfirmDeleteRecurringPrompt
        strings.calendarRecurringUpdatePrompt = FrontendStrings.uiComponentsCalendarEventConfirmUpdateRecurringPrompt
        strings.calendarRepeat = FrontendStrings.uiComponentsCalendarEventRepeatFreqLabel
        strings.calendarRepeatCustom = FrontendStrings.uiPanelProfileDateFormatFormatsCustom
        strings.calendarRepeatDaily = FrontendStrings.uiComponentsCalendarEventRepeatFreqDaily
        strings.calendarRepeatInterval = { L10n.NativeHome.Calendar.repeatInterval($0) }
        strings.calendarRepeatMonthly = FrontendStrings.uiComponentsCalendarEventRepeatFreqMonthly
        strings.calendarRepeatNone = FrontendStrings.uiComponentsCalendarEventRepeatFreqNone
        strings.calendarRepeatWeekly = FrontendStrings.uiComponentsCalendarEventRepeatFreqWeekly
        strings.calendarRepeatYearly = FrontendStrings.uiComponentsCalendarEventRepeatFreqYearly
        strings.calendarSave = FrontendStrings.uiComponentsCalendarEventSave
        strings.calendarStart = FrontendStrings.uiComponentsCalendarEventStart
        strings.calendarSummary = FrontendStrings.uiComponentsCalendarEventSummary
        strings.calendarTentative = FrontendStrings.uiComponentsCalendarEventTentative
        strings.calendarThisAndFuture = FrontendStrings.uiComponentsCalendarEventRecurrenceRangeThisAndFuture
        strings.calendarThisEvent = FrontendStrings.uiComponentsCalendarEventRecurrenceRangeThisEvent
        strings.calendarToday = FrontendStrings.uiComponentsCalendarToday
        strings.cancelLabel = L10n.cancelLabel
        strings.closeLabel = L10n.closeLabel
        strings.discoveredAdd = FrontendStrings.uiPanelConfigAppsRegistriesAdd
        strings.discoveredIgnore = FrontendStrings.uiPanelConfigIntegrationsIgnoreIgnore
        strings.discoveredNone = L10n.NativeHome.Discovered.none
        strings.discoveredOpenConfigurationUrl = L10n.NativeHome.Discovered.openConfigurationUrl
        strings.discoveredTitle = FrontendStrings.uiPanelConfigIntegrationsDiscovered
        strings.energyBadgeGasFlow = FrontendStrings.uiPanelConfigEnergyGasDialogGasFlowRate
        strings.energyBadgePower = FrontendStrings.uiPanelLovelaceCardsEnergyPowerTotalTitle
        strings.energyBadgeWaterFlow = FrontendStrings.uiPanelConfigEnergyWaterDialogWaterFlowRate
        strings.energyBalanceExported = { L10n.NativeHome.Energy.Balance.exported($0) }
        strings.energyBalanceImported = { L10n.NativeHome.Energy.Balance.imported($0) }
        strings.energyBalanceNetExport = { L10n.NativeHome.Energy.Balance.netExport($0) }
        strings.energyBalanceNetImport = { L10n.NativeHome.Energy.Balance.netImport($0) }
        strings.energyBattery = FrontendStrings.uiPanelLovelaceCardsEnergyEnergyDistributionBattery
        strings.energyCardDevicesDetail = FrontendStrings.uiPanelEnergyCardsEnergyDevicesDetailGraphTitle
        strings.energyCardEnergyFlow = FrontendStrings.uiPanelEnergyCardsEnergySankeyTitle
        strings.energyCardGasConsumption = FrontendStrings.uiPanelEnergyCardsEnergyGasGraphTitle
        strings.energyCardGasFlow = FrontendStrings.uiPanelEnergyCardsGasSankeyTitle
        strings.energyCardGasFlowNow = FrontendStrings.uiPanelEnergyCardsGasFlowSankeyTitle
        strings.energyCardGridBalance = FrontendStrings.uiPanelEnergyCardsEnergyGridBalanceTitle
        strings.energyCardPowerFlow = FrontendStrings.uiPanelEnergyCardsPowerSankeyTitle
        strings.energyCardPowerProfile = FrontendStrings.uiPanelEnergyCardsPowerSourcesGraphTitle
        strings.energyCardSolarProduction = FrontendStrings.uiPanelEnergyCardsEnergySolarGraphTitle
        strings.energyCardWaterConsumption = FrontendStrings.uiPanelEnergyCardsEnergyWaterGraphTitle
        strings.energyCardWaterFlow = FrontendStrings.uiPanelEnergyCardsWaterSankeyTitle
        strings.energyCardWaterFlowNow = FrontendStrings.uiPanelEnergyCardsWaterFlowSankeyTitle
        strings.energyCompareInfo = { FrontendStrings.format(
            FrontendStrings.uiPanelLovelaceCardsEnergyEnergyCompareInfo,
            ["start": $0, "end": $1]
        ) }
        strings.energyDateCombineSources = FrontendStrings.uiPanelLovelaceComponentsEnergyPeriodSelectorCombineSources
        strings.energyDateCompare = FrontendStrings.uiPanelLovelaceComponentsEnergyPeriodSelectorCompare
        strings.energyDateDownloadData = FrontendStrings.uiPanelHistoryDownloadData
        strings.energyDateLast12Months = FrontendStrings.uiComponentsDateRangePickerRangesNow12m
        strings.energyDateLast365Days = FrontendStrings.uiComponentsDateRangePickerRangesNow365d
        strings.energyDateMoreOptions = FrontendStrings.uiPanelLovelaceEditorEditCardOptions
        strings.energyDateNext = FrontendStrings.uiPanelLovelaceComponentsEnergyPeriodSelectorNext
        strings.energyDateNow = FrontendStrings.uiPanelLovelaceComponentsEnergyPeriodSelectorNow
        strings.energyDatePrevious = FrontendStrings.uiPanelLovelaceComponentsEnergyPeriodSelectorPrevious
        strings.energyDateSelectPeriod = FrontendStrings.uiComponentsDateRangePickerSelectDateRange
        strings.energyDateThisQuarter = FrontendStrings.uiComponentsDateRangePickerRangesThisQuarter
        strings.energyDevices = FrontendStrings.uiPanelEnergyCardsEnergyDevicesGraphTitle
        strings.energyDistribution = FrontendStrings.uiPanelEnergyCardsEnergyDistributionTitle
        strings.energyFailed = L10n.NativeHome.Energy.failed
        strings.energyGas = FrontendStrings.uiPanelLovelaceCardsEnergyEnergyDistributionGas
        strings.energyGaugeEntityNotFound = FrontendStrings.uiPanelLovelaceEditorHeadingBadgesEntityNotFound
        strings.energyGaugeLowCarbonConsumed = FrontendStrings
            .uiPanelLovelaceCardsEnergyCarbonConsumedGaugeLowCarbonEnergyConsumed
        strings.energyGaugeLowCarbonNotCalculated = FrontendStrings
            .uiPanelLovelaceCardsEnergyCarbonConsumedGaugeLowCarbonEnergyNotCalculated
        strings.energyGaugeLowCarbonTooltip = FrontendStrings
            .uiPanelLovelaceCardsEnergyCarbonConsumedGaugeCardIndicatesEnergyUsed
        strings.energyGaugeNetConsumedGrid = FrontendStrings
            .uiPanelLovelaceCardsEnergyGridNeutralityGaugeNetConsumedGrid
        strings.energyGaugeNetReturnedGrid = FrontendStrings
            .uiPanelLovelaceCardsEnergyGridNeutralityGaugeNetReturnedGrid
        strings.energyGaugeNeutralityColors = FrontendStrings.uiPanelLovelaceCardsEnergyGridNeutralityGaugeColorExplain
        strings.energyGaugeNeutralityNotCalculated = FrontendStrings
            .uiPanelLovelaceCardsEnergyGridNeutralityGaugeGridNeutralityNotCalculated
        strings.energyGaugeNeutralityTooltip = FrontendStrings
            .uiPanelLovelaceCardsEnergyGridNeutralityGaugeEnergyDependency
        strings.energyGaugeNotProducedSolar = FrontendStrings
            .uiPanelLovelaceCardsEnergySolarConsumedGaugeNotProducedSolarEnergy
        strings.energyGaugeSelfConsumedSolar = FrontendStrings
            .uiPanelLovelaceCardsEnergySolarConsumedGaugeSelfConsumedSolarEnergy
        strings.energyGaugeSelfSufficiency = FrontendStrings
            .uiPanelLovelaceCardsEnergySelfSufficiencyGaugeSelfSufficiencyQuota
        strings.energyGaugeSelfSufficiencyNotCalculated = FrontendStrings
            .uiPanelLovelaceCardsEnergySelfSufficiencyGaugeSelfSufficiencyCouldNotCalc
        strings.energyGaugeSelfSufficiencyTooltip = FrontendStrings
            .uiPanelLovelaceCardsEnergySelfSufficiencyGaugeCardIndicatesSelfSufficiencyQuota
        strings.energyGaugeSolarConsumedBatteryTooltip = FrontendStrings
            .uiPanelLovelaceCardsEnergySolarConsumedGaugeCardIndicatesSolarEnergyUsedChargeHomeBat
        strings.energyGaugeSolarConsumedNotCalculated = FrontendStrings
            .uiPanelLovelaceCardsEnergySolarConsumedGaugeSelfConsumedSolarCouldNotCalc
        strings.energyGaugeSolarConsumedTooltip = FrontendStrings
            .uiPanelLovelaceCardsEnergySolarConsumedGaugeCardIndicatesSolarEnergyUsed
        strings.energyGraphChangeChartType = FrontendStrings.uiPanelLovelaceCardsEnergyEnergyDevicesGraphChangeChartType
        strings.energyGraphConsumption = FrontendStrings.uiPanelLovelaceCardsEnergyPowerGraphUsage
        strings.energyGraphNetCost = { FrontendStrings.format(
            FrontendStrings.uiPanelLovelaceCardsEnergyEnergyUsageGraphTotalCost,
            ["cost": $0]
        ) }
        strings.energyGraphNoData = FrontendStrings.uiPanelLovelaceCardsEnergyNoData
        strings.energyGraphNoDataPeriod = FrontendStrings.uiPanelLovelaceCardsEnergyNoDataPeriod
        strings.energyGraphOther = FrontendStrings.uiPanelLovelaceCardsEnergyEnergyDevicesDetailGraphOther
        strings.energyGraphProduction = { FrontendStrings.format(
            FrontendStrings.uiPanelLovelaceCardsEnergyEnergySolarGraphProduction,
            ["name": $0]
        ) }
        strings.energyGraphTotal = { FrontendStrings.format(
            FrontendStrings.uiPanelLovelaceCardsEnergyEnergyResourceGraphTotalConsumed,
            ["num": $0, "unit": ""]
        ).trimmingCharacters(in: .whitespaces) }
        strings.energyGraphTotalProduced = { L10n.NativeHome.Energy.Graph.totalProduced($0) }
        strings.energyGrid = FrontendStrings.uiPanelLovelaceCardsEnergyEnergyDistributionGrid
        strings.energyHome = FrontendStrings.uiPanelLovelaceEditorCardEnergySourcesTableTypeOptionsHome
        strings.energyNotSetUp = L10n.NativeHome.Energy.notSetUp
        strings.energyPhraseBatteryTotal = FrontendStrings.uiPanelLovelaceCardsEnergyEnergySourcesTableBatteryTotal
        strings.energyPhraseGasTotal = FrontendStrings.uiPanelLovelaceCardsEnergyEnergySourcesTableGasTotal
        strings.energyPhraseGridTotal = FrontendStrings.uiPanelLovelaceCardsEnergyEnergySourcesTableGridTotal
        strings.energyPhraseLowCarbon = FrontendStrings.uiPanelLovelaceCardsEnergyEnergyDistributionLowCarbon
        strings.energyPhraseNamedBatteryCharged = { FrontendStrings.format(
            FrontendStrings.uiPanelLovelaceCardsEnergyEnergySourcesTableNamedBatteryCharged,
            ["name": $0]
        ) }
        strings.energyPhraseNamedBatteryDischarged = { FrontendStrings.format(
            FrontendStrings.uiPanelLovelaceCardsEnergyEnergySourcesTableNamedBatteryDischarged,
            ["name": $0]
        ) }
        strings.energyPhraseNamedGridConsumed = { FrontendStrings.format(
            FrontendStrings.uiPanelLovelaceCardsEnergyEnergyUsageGraphNamedGridConsumed,
            ["name": $0]
        ) }
        strings.energyPhraseNamedGridExported = { FrontendStrings.format(
            FrontendStrings.uiPanelLovelaceCardsEnergyEnergySourcesTableNamedGridExported,
            ["name": $0]
        ) }
        strings.energyPhraseNamedGridImported = { FrontendStrings.format(
            FrontendStrings.uiPanelLovelaceCardsEnergyEnergySourcesTableNamedGridImported,
            ["name": $0]
        ) }
        strings.energyPhraseOverReportedConsumption = FrontendStrings
            .uiPanelLovelaceCardsEnergyEnergyDevicesDetailGraphOverReportedConsumption
        strings.energyPhraseSolarTotal = FrontendStrings.uiPanelLovelaceCardsEnergyEnergySourcesTableSolarTotal
        strings.energyPhraseTotalCosts = FrontendStrings.uiPanelLovelaceCardsEnergyEnergySourcesTableTotalCosts
        strings.energyPhraseUntracked = { L10n.NativeHome.Energy.Phrase.untracked($0) }
        strings.energyPhraseUntrackedConsumption = FrontendStrings
            .uiPanelLovelaceCardsEnergyEnergyDevicesDetailGraphUntrackedConsumption
        strings.energyPhraseWaterTotal = FrontendStrings.uiPanelLovelaceCardsEnergyEnergySourcesTableWaterTotal
        strings.energySolar = FrontendStrings.uiPanelLovelaceCardsEnergyEnergyDistributionSolar
        strings.energyTableCost = FrontendStrings.uiPanelLovelaceCardsEnergyEnergySourcesTableCost
        strings.energyTableEnergy = FrontendStrings.uiPanelLovelaceCardsEnergyEnergySourcesTableEnergy
        strings.energyTablePreviousCost = FrontendStrings.uiPanelLovelaceCardsEnergyEnergySourcesTablePreviousCost
        strings.energyTablePreviousEnergy = FrontendStrings.uiPanelLovelaceCardsEnergyEnergySourcesTablePreviousEnergy
        strings.energyTableSource = FrontendStrings.uiPanelLovelaceCardsEnergyEnergySourcesTableSource
        strings.energyTotal = FrontendStrings.uiPanelLovelaceCardsEnergyEnergyDevicesGraphTotalEnergyUsage
        strings.energyTotals = FrontendStrings.uiPanelEnergyCardsEnergySourcesTableTitle
        strings.energyUsage = FrontendStrings.uiPanelEnergyCardsEnergyUsageGraphTitle
        strings.energyViewElectricity = FrontendStrings.uiPanelEnergyTitleElectricity
        strings.energyViewGas = FrontendStrings.uiPanelLovelaceCardsEnergyEnergyDistributionGas
        strings.energyViewNow = FrontendStrings.uiPanelLovelaceComponentsEnergyPeriodSelectorNow
        strings.energyViewSummary = FrontendStrings.uiComponentsCalendarEventSummary
        strings.energyViewWater = FrontendStrings.uiPanelLovelaceCardsEnergyEnergyDistributionWater
        strings.energyWater = FrontendStrings.uiPanelLovelaceCardsEnergyEnergyDistributionWater
        strings.errorLabel = L10n.errorLabel
        strings.historyChangeSources = FrontendStrings.uiPanelHistoryChangeSources
        strings.historyClearFilter = FrontendStrings.uiComponentsSubpageDataTableClearFilter
        strings.historyFailed = L10n.NativeHome.History.failed
        strings.historyNoResults = FrontendStrings.uiPanelHistoryNoResults
        strings.historyNoResultsTitle = FrontendStrings.uiPanelHistoryNoResultsTitle
        strings.historyNoTargets = FrontendStrings.uiPanelHistoryNoTargets
        strings.historyRangeLast12Hours = FrontendStrings.uiComponentsDateRangePickerRangesNow12h
        strings.historyRangeLast24Hours = FrontendStrings.uiComponentsDateRangePickerRangesNow24h
        strings.historyRangeLast30Days = FrontendStrings.uiComponentsDateRangePickerRangesNow30d
        strings.historyRangeLast7Days = FrontendStrings.uiComponentsDateRangePickerRangesNow7d
        strings.historyRangeLastHour = FrontendStrings.uiComponentsDateRangePickerRangesNow1h
        strings.historyRangeSelect = FrontendStrings.uiComponentsDateRangePickerSelect
        strings.historyRangeThisMonth = FrontendStrings.uiComponentsDateRangePickerRangesThisMonth
        strings.historyRangeThisWeek = FrontendStrings.uiComponentsDateRangePickerRangesThisWeek
        strings.historyRangeThisYear = FrontendStrings.uiComponentsDateRangePickerRangesThisYear
        strings.historyRangeTimeFrom = FrontendStrings.uiComponentsDateRangePickerTimeFrom
        strings.historyRangeTimeTo = FrontendStrings.uiComponentsDateRangePickerTimeTo
        strings.historyRangeToday = FrontendStrings.uiComponentsDateRangePickerRangesToday
        strings.historyRangeYesterday = FrontendStrings.uiComponentsDateRangePickerRangesYesterday
        strings.historyShowResults = { count in
            count == 1 ? L10n.NativeHome.History.ShowResults.one(count) : FrontendStrings.format(
                FrontendStrings.uiComponentsSubpageDataTableShowResults,
                ["number": count]
            )
        }
        strings.historySources = FrontendStrings.uiPanelHistorySources
        strings
            .historySourcesCount = { FrontendStrings.format(FrontendStrings.uiPanelHistorySourcesCount, ["count": $0]) }
        strings.historyStartSearch = FrontendStrings.uiPanelHistoryStartSearch
        strings.historyStartSearchTitle = FrontendStrings.uiPanelHistoryStartSearchTitle
        strings.historyTargetAdd = FrontendStrings.uiComponentsTargetPickerAddTarget
        strings.historyTargetAreas = FrontendStrings.uiComponentsTargetPickerTypeAreas
        strings.historyTargetDevices = FrontendStrings.uiComponentsTargetPickerTypeDevices
        strings.historyTargetEntities = FrontendStrings.uiComponentsTargetPickerTypeEntities
        strings.historyTargetEntitiesCount = { count in
            FrontendStrings.format(FrontendStrings.uiPanelConfigMatterPanelEntityCount, ["count": count])
        }
        strings.historyTargetLabels = FrontendStrings.uiComponentsTargetPickerTypeLabels
        strings.historyTargetNoTargets = FrontendStrings.uiComponentsTargetPickerNoTargets
        strings.historyTargetRemove = FrontendStrings.uiComponentsTargetPickerRemove
        strings.logbookFailed = L10n.NativeHome.Logbook.failed
        strings.logbookNoResults = FrontendStrings.uiPanelLogbookNoResults
        strings.logbookNoTargets = FrontendStrings.uiPanelLogbookNoTargets
        strings.mapActivity = FrontendStrings.uiPanelLovelaceCardsMapOverviewActivity
        strings.mapActivityUnavailable = FrontendStrings.uiPanelLovelaceCardsMapOverviewActivityUnavailable
        strings.mapBack = FrontendStrings.uiCommonBack
        strings.mapDevices = FrontendStrings.uiPanelLovelaceCardsMapOverviewDevices
        strings.mapDirections = FrontendStrings.uiPanelLovelaceCardsMapOverviewDirections
        strings.mapMe = FrontendStrings.uiPanelLovelaceCardsMapOverviewMe
        strings.mapNoActivity = FrontendStrings.uiPanelLovelaceCardsMapOverviewNoActivity
        strings.mapNoOneHere = FrontendStrings.format(
            FrontendStrings.uiPanelLovelaceCardsMapOverviewPeopleInZone,
            ["count": 0]
        )
        strings.mapOnePerson = L10n.NativeHome.Map.onePerson
        strings.mapPeople = FrontendStrings.uiPanelLovelaceCardsMapOverviewPeople
        strings.mapPeopleCount = { FrontendStrings.format(
            FrontendStrings.uiPanelLovelaceCardsMapOverviewPeopleInZone,
            ["count": $0]
        ) }
        strings.mapResetFocus = FrontendStrings.uiPanelLovelaceCardsMapResetFocus
        strings.mapSettings = FrontendStrings.panelConfig
        strings.mapShowList = L10n.NativeHome.Map.showList
        strings.mapShowMore = FrontendStrings.uiPanelLovelaceCardsMapOverviewShowMore
        strings.mapZones = FrontendStrings.uiPanelLovelaceCardsMapOverviewZones
        strings.okLabel = L10n.okLabel
        strings.repairsBreaksInVersion = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigRepairsDialogBreaksInVersion,
            ["version": $0]
        ) }
        strings.repairsCreatedAtBy = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigRepairsCreatedAtBy,
            ["date": $0, "integration": $1]
        ) }
        strings.repairsCritical = FrontendStrings.uiPanelConfigRepairsCritical
        strings.repairsError = FrontendStrings.uiPanelConfigRepairsError
        strings.repairsFailed = L10n.NativeHome.Repairs.failed
        strings.repairsIgnore = FrontendStrings.uiPanelConfigRepairsDialogIgnore
        strings.repairsIgnoredInVersion = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigRepairsDialogIgnoredInVersion,
            ["version": $0]
        ) }
        strings.repairsIgnoredInVersionShort = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigRepairsDialogIgnoredInVersionShort,
            ["version": $0]
        ) }
        strings.repairsLearnMore = FrontendStrings.uiPanelConfigRepairsDialogLearn
        strings.repairsNoRepairs = FrontendStrings.uiPanelConfigRepairsNoRepairs
        strings.repairsRepair = FrontendStrings.uiPanelConfigRepairsDialogFix
        strings.repairsReportedBy = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigRepairsReportedBy,
            ["integration": $0]
        ) }
        strings.repairsShowIgnored = FrontendStrings.uiPanelConfigRepairsShowIgnored
        strings.repairsTitle = FrontendStrings.uiPanelConfigRepairsCaption
        strings.repairsUnignore = FrontendStrings.uiPanelConfigRepairsDialogUnignore
        strings.todoActive = FrontendStrings.uiPanelLovelaceCardsTodoListUncheckedItems
        strings.todoAddItem = FrontendStrings.uiPanelLovelaceCardsTodoListAddItem
        strings.todoClearConfirmMessage = L10n.NativeHome.Todo.clearConfirmMessage
        strings.todoClearConfirmTitle = FrontendStrings.uiPanelLovelaceCardsTodoListDeleteConfirmTitle
        strings.todoClearItems = FrontendStrings.uiPanelLovelaceCardsTodoListClearItems
        strings.todoCompleted = FrontendStrings.uiComponentsTodoItemCompleted
        strings.todoDeleteConfirm = FrontendStrings.uiComponentsTodoItemConfirmDeletePrompt
        strings.todoDeleteItem = FrontendStrings.uiPanelLovelaceCardsTodoListDeleteItem
        strings.todoDescription = FrontendStrings.uiComponentsTodoItemDescription
        strings.todoDue = FrontendStrings.uiComponentsTodoItemDue
        strings.todoEditItem = FrontendStrings.uiComponentsTodoItemEdit
        strings.todoNoItems = FrontendStrings.uiPanelLovelaceCardsTodoListNoUncheckedItems
        strings.todoNoLists = L10n.NativeHome.Todo.noLists
        strings.todoSave = FrontendStrings.uiComponentsTodoItemSave
        strings.todoSummary = FrontendStrings.uiComponentsTodoItemSummary
        strings.todoToday = FrontendStrings.uiPanelLovelaceCardsTodoListToday
        strings.unavailablePageMessage = L10n.NativeHome.Unavailable.Page.message
        strings.updatesCheck = FrontendStrings.uiPanelConfigUpdatesCheckUpdates
        strings.updatesGroupApps = FrontendStrings.uiPanelConfigUpdatesGroupApps
        strings.updatesGroupSystem = FrontendStrings.uiPanelConfigUpdatesGroupSystem
        strings.updatesInstalling = FrontendStrings.uiCardUpdateInstalling
        strings.updatesNoArea = FrontendStrings.uiPanelConfigIntegrationsConfigEntryNoArea
        strings.updatesNoNewUpdates = FrontendStrings.uiPanelConfigUpdatesNoNewUpdates
        strings.updatesNoUpdateEntitiesMessage = FrontendStrings.uiPanelConfigUpdatesNoUpdateEntitiesDescription
        strings.updatesNoUpdateEntitiesTitle = FrontendStrings.uiPanelConfigUpdatesNoUpdateEntitiesTitle
        strings.updatesNoUpdates = FrontendStrings.uiPanelConfigUpdatesNoUpdates
        strings.updatesNotInstallableTitle = L10n.NativeHome.Updates.notInstallableTitle
        strings.updatesNotLoadedMessage = FrontendStrings.uiPanelConfigUpdatesUpdateIntegrationsNotLoadedDescription
        strings.updatesShowSkipped = FrontendStrings.uiPanelConfigUpdatesShowSkipped
        strings.updatesSkipped = FrontendStrings.uiPanelConfigUpdatesSkipped
        strings.updatesSkippedTitle = L10n.NativeHome.Updates.skippedTitle
        strings.updatesTitle = FrontendStrings.uiPanelConfigUpdatesCaption
        strings.updatesUpdate = FrontendStrings.uiCommonUpdate
        strings.updatesUpdateAll = FrontendStrings.uiPanelConfigUpdatesUpdateAll
        strings.system = .app
        strings.mediaBrowserChoosePlayer = FrontendStrings.uiComponentsMediaBrowserChoosePlayer
        strings.mediaBrowserError = FrontendStrings.uiComponentsMediaBrowserMediaBrowsingError
        strings.mediaBrowserNoItems = FrontendStrings.uiComponentsMediaBrowserNoItems
        strings.mediaBrowserNotShown = { L10n.NativeHome.MediaBrowser.notShown($0) }
        strings.mediaBrowserNothingPlaying = FrontendStrings.uiCardMediaPlayerNothingPlaying
        strings.mediaBrowserPlay = FrontendStrings.uiComponentsMediaBrowserPlay
        strings.mediaBrowserRetry = FrontendStrings.uiCommonRetry
        strings.mediaBrowserThisDevice = FrontendStrings.uiComponentsMediaBrowserThisDevice
        strings.profileAccessTokensConfirmDeleteText = { FrontendStrings.format(
            FrontendStrings.uiPanelProfileLongLivedAccessTokensConfirmDeleteText,
            ["name": $0]
        ) }
        strings.profileAccessTokensConfirmDeleteTitle = FrontendStrings
            .uiPanelProfileLongLivedAccessTokensConfirmDeleteTitle
        strings.profileAccessTokensCreate = FrontendStrings.uiPanelProfileLongLivedAccessTokensCreate
        strings.profileAccessTokensCreated = { FrontendStrings.format(
            FrontendStrings.uiPanelProfileLongLivedAccessTokensCreated,
            ["date": $0]
        ) }
        strings.profileAccessTokensCreatedTitle = { FrontendStrings.format(
            FrontendStrings.uiPanelProfileLongLivedAccessTokensCreatedTitle,
            ["name": $0]
        ) }
        strings.profileAccessTokensCreateFailed = FrontendStrings.uiPanelProfileLongLivedAccessTokensCreateFailed
        strings.profileAccessTokensDeleteFailed = FrontendStrings.uiPanelProfileLongLivedAccessTokensDeleteFailed
        strings.profileAccessTokensDescription = FrontendStrings.uiPanelProfileLongLivedAccessTokensDescription
        strings.profileAccessTokensEmpty = FrontendStrings.uiPanelProfileLongLivedAccessTokensEmptyState
        strings.profileAccessTokensGenerateQRCode = FrontendStrings.uiPanelProfileLongLivedAccessTokensGenerateQrCode
        strings.profileAccessTokensHeader = FrontendStrings.uiPanelProfileLongLivedAccessTokensHeader
        strings.profileAccessTokensLearnMore = FrontendStrings.uiPanelProfileLongLivedAccessTokensLearnAuthRequests
        strings.profileAccessTokensName = FrontendStrings.uiPanelProfileLongLivedAccessTokensName
        strings.profileAccessTokensNameExists = FrontendStrings.uiPanelProfileLongLivedAccessTokensNameExists
        strings.profileAccessTokensPromptCopy = FrontendStrings.uiPanelProfileLongLivedAccessTokensPromptCopyToken
        strings.profileAccentColor = FrontendStrings.uiPanelProfileThemesAccentColor
        strings.profileChangePassword = FrontendStrings.uiPanelConfigUsersEditorChangePassword
        strings.profileChangePasswordConfirm = FrontendStrings.uiPanelProfileChangePasswordConfirmNewPassword
        strings.profileChangePasswordCurrent = FrontendStrings.uiPanelProfileChangePasswordCurrentPassword
        strings.profileChangePasswordDeleteFailed = FrontendStrings.uiPanelProfileChangePasswordDeleteFailed
        strings.profileChangePasswordLogOutAll = FrontendStrings.uiPanelProfileChangePasswordLogoutAllSessions
        strings.profileChangePasswordLogOutAllText = FrontendStrings.uiPanelProfileChangePasswordLogoutAllSessionsText
        strings.profileChangePasswordMismatch = FrontendStrings.uiPanelProfileChangePasswordErrorNewMismatch
        strings.profileChangePasswordNew = FrontendStrings.uiPanelProfileChangePasswordNewPassword
        strings.profileChangePasswordNewIsOld = FrontendStrings.uiPanelProfileChangePasswordErrorNewIsOld
        strings.profileChangePasswordSubmit = FrontendStrings.uiPanelProfileChangePasswordSubmit
        strings.profileChangePasswordSuccess = FrontendStrings.uiPanelProfileChangePasswordSuccess
        strings.profileCopied = FrontendStrings.uiCommonCopiedClipboard
        strings.profileCopy = FrontendStrings.uiCommonCopy
        strings.profileCustomizeSidebar = FrontendStrings.uiPanelProfileCustomizeSidebarHeader
        strings.profileDashboard = FrontendStrings.uiPanelProfileDashboardHeader
        strings.profileDashboardClimate = FrontendStrings.panelClimate
        strings.profileDashboardDescription = FrontendStrings.uiPanelProfileDashboardDescription
        strings.profileDashboardEnergy = FrontendStrings.panelEnergy
        strings.profileDashboardHome = FrontendStrings.uiPanelProfileDashboardHome
        strings.profileDashboardLight = FrontendStrings.panelLight
        strings.profileDashboardLovelace = FrontendStrings.uiPanelProfileDashboardLovelace
        strings.profileDashboardMaintenance = FrontendStrings.panelMaintenance
        strings.profileDashboardSecurity = FrontendStrings.panelSecurity
        strings.profileDashboardSystem = FrontendStrings.uiPanelProfileDashboardSystem
        strings.profileDateFormat = FrontendStrings.uiPanelProfileDateFormatHeader
        strings.profileDateFormatDescription = FrontendStrings.uiPanelProfileDateFormatDescription
        strings.profileDateFormatDMY = FrontendStrings.uiPanelProfileDateFormatFormatsDMY
        strings.profileDateFormatMDY = FrontendStrings.uiPanelProfileDateFormatFormatsMDY
        strings.profileDateFormatYMD = FrontendStrings.uiPanelProfileDateFormatFormatsYMD
        strings.profileDelete = FrontendStrings.uiCommonDelete
        strings.profileDeleteAll = FrontendStrings.uiCommonDeleteAll
        strings.profileDisable = FrontendStrings.uiPanelProfileMfaDisable
        strings.profileEdit = FrontendStrings.uiCommonEdit
        strings.profileEditName = FrontendStrings.uiPanelProfileEditProfileName
        strings.profileEditNameHelper = FrontendStrings.uiPanelProfileEditProfileNameHelper
        strings.profileEditNameHelperReadOnly = FrontendStrings.uiPanelProfileEditProfileNameHelperYaml
        strings.profileEditNameRequired = FrontendStrings.uiPanelProfileEditProfileNameErrorMsg
        strings.profileEditNoPerson = FrontendStrings.uiPanelProfileEditProfileNoPerson
        strings.profileEditPictureReadOnly = FrontendStrings.uiPanelProfileEditProfilePictureNotEditable
        strings.profileEditProfile = FrontendStrings.uiPanelProfileEditProfileTitle
        strings.profileEntityIdPicker = FrontendStrings.uiPanelProfileEntityIdPickerTitle
        strings.profileEntityIdPickerDescription = FrontendStrings.uiPanelProfileEntityIdPickerDescription
        strings.profileFirstWeekday = FrontendStrings.uiPanelProfileFirstWeekdayHeader
        strings.profileFirstWeekdayDescription = FrontendStrings.uiPanelProfileFirstWeekdayDescription
        strings.profileFormatLanguage = FrontendStrings.uiPanelProfileDateFormatFormatsLanguage
        strings.profileFormatSystem = FrontendStrings.uiPanelProfileDateFormatFormatsSystem
        strings.profileHelpTranslating = FrontendStrings.uiPanelProfileLanguageLinkPromo
        strings.profileIsOwner = FrontendStrings.uiPanelProfileIsOwner
        strings.profileLanguage = FrontendStrings.uiPanelConfigCoreSectionCoreCoreConfigLanguage
        strings.profileLocalization = FrontendStrings.uiPanelProfileLocalizationHeader
        strings.profileLocalizationDescription = FrontendStrings.uiPanelProfileLocalizationDescription
        strings.profileLocalizationDetail = FrontendStrings.uiPanelProfileLocalizationDetail
        // The app's servers, and logging out of one, are in its own settings: the profile's "Log out"
        // says that is where it leads.
        strings.profileLogOut = L10n.NativeHome.Profile.serverSettings
        strings.profileLogOutText = L10n.NativeHome.Profile.serverSettingsText
        strings.profileLogOutTitle = L10n.NativeHome.Profile.serverSettingsTitle
        strings.profileMFAConfirmDisable = { FrontendStrings.format(
            FrontendStrings.uiPanelProfileMfaConfirmDisable,
            ["name": $0]
        ) }
        strings.profileMFAEnable = FrontendStrings.uiPanelProfileMfaEnable
        strings.profileMFAHeader = FrontendStrings.uiPanelProfileMfaHeader
        strings.profileNo = FrontendStrings.uiCommonNo
        strings.profileNumberFormat = FrontendStrings.uiPanelProfileNumberFormatHeader
        strings.profileNumberFormatDescription = FrontendStrings.uiPanelProfileNumberFormatDescription
        strings.profileNumberFormatNone = FrontendStrings.uiPanelProfileNumberFormatFormatsNone
        strings.profilePrimaryColor = FrontendStrings.uiPanelProfileThemesPrimaryColor
        strings.profileSecurity = FrontendStrings.uiPanelProfileTabsSecurity
        strings.profileSecurityDescription = FrontendStrings.uiPanelProfileSecurityDescription
        strings.profileSessionsAndroidApp = FrontendStrings.uiPanelProfileRefreshTokensAndroidApp
        strings
            .profileSessionsConfirmDisableExpirationText = {
                FrontendStrings.format(
                    FrontendStrings.uiPanelProfileRefreshTokensConfirmDisableTokenExpirationText,
                    ["name": $0]
                )
            }
        strings.profileSessionsConfirmDisableExpirationTitle = FrontendStrings
            .uiPanelProfileRefreshTokensConfirmDisableTokenExpirationTitle
        strings.profileSessionsConfirmDeleteAll = FrontendStrings.uiPanelProfileRefreshTokensConfirmDeleteAll
        strings.profileSessionsConfirmDeleteAllTitle = FrontendStrings.uiPanelProfileRefreshTokensConfirmDeleteAllTitle
        strings.profileSessionsConfirmDeleteText = { FrontendStrings.format(
            FrontendStrings.uiPanelProfileRefreshTokensConfirmDeleteText,
            ["name": $0]
        ) }
        strings.profileSessionsConfirmDeleteTitle = FrontendStrings.uiPanelProfileRefreshTokensConfirmDeleteTitle
        strings.profileSessionsCreated = { FrontendStrings.format(
            FrontendStrings.uiPanelProfileLongLivedAccessTokensCreated,
            ["date": $0]
        ) }
        strings.profileSessionsCurrent = FrontendStrings.uiPanelProfileRefreshTokensCurrentSession
        strings.profileSessionsDeleteAll = FrontendStrings.uiPanelProfileRefreshTokensDeleteAllTokens
        strings.profileSessionsDeleteFailed = FrontendStrings.uiPanelProfileRefreshTokensDeleteFailed
        strings.profileSessionsDescription = FrontendStrings.uiPanelProfileRefreshTokensDescription
        strings.profileSessionsDisableExpiration = FrontendStrings.uiPanelProfileRefreshTokensDisableTokenExpiration
        strings.profileSessionsDisableExpirationFailed = FrontendStrings
            .uiPanelProfileRefreshTokensDisableExpirationFailed
        strings.profileSessionsEnableExpiration = FrontendStrings.uiPanelProfileRefreshTokensEnableTokenExpiration
        strings.profileSessionsEnableExpirationFailed = FrontendStrings
            .uiPanelProfileRefreshTokensEnableExpirationFailed
        strings.profileSessionsExpires = { FrontendStrings.format(
            FrontendStrings.uiPanelProfileRefreshTokensExpiresIn,
            ["date": $0]
        ) }
        strings.profileSessionsHeader = FrontendStrings.uiPanelProfileRefreshTokensHeader
        strings.profileSessionsIOSApp = FrontendStrings.uiPanelProfileRefreshTokensIosApp
        strings.profileSessionsLastUsed = { FrontendStrings.format(
            FrontendStrings.uiPanelProfileRefreshTokensLastUsed,
            ["date": $0, "location": $1]
        ) }
        strings.profileSessionsNeverExpires = FrontendStrings.uiPanelProfileRefreshTokensNeverExpires
        strings.profileSessionsNotUsed = FrontendStrings.uiPanelProfileRefreshTokensNotUsed
        strings.profileTheme = FrontendStrings.uiPanelProfileThemesHeader
        strings.profileThemeAuto = FrontendStrings.uiPanelProfileThemesDarkModeAuto
        strings.profileThemeDark = FrontendStrings.uiPanelProfileThemesDarkModeDark
        strings.profileThemeLearnMore = FrontendStrings.uiPanelProfileThemesLinkPromo
        strings.profileThemeLight = FrontendStrings.uiPanelProfileThemesDarkModeLight
        strings.profileThemeMode = FrontendStrings.uiPanelProfileThemesThemeMode
        strings.profileThemeNoThemes = FrontendStrings.uiPanelProfileThemesErrorNoTheme
        strings.profileThemeCustomColors = FrontendStrings.uiPanelProfileThemesColors
        strings.profileThemeFixedColors = { FrontendStrings.format(
            FrontendStrings.uiPanelProfileThemesModeSetByThemeNone,
            ["theme": $0]
        ) }
        strings.profileThemeOnlyDark = { FrontendStrings.format(
            FrontendStrings.uiPanelProfileThemesModeSetByThemeDark,
            ["theme": $0]
        ) }
        strings.profileThemeOnlyLight = { FrontendStrings.format(
            FrontendStrings.uiPanelProfileThemesModeSetByThemeLight,
            ["theme": $0]
        ) }
        strings.profileThemeSetsAccentColor = { FrontendStrings.format(
            FrontendStrings.uiPanelProfileThemesColorsSetByThemeAccent,
            ["theme": $0]
        ) }
        strings.profileThemeSetsBothColors = { FrontendStrings.format(
            FrontendStrings.uiPanelProfileThemesColorsSetByThemeBoth,
            ["theme": $0]
        ) }
        strings.profileThemeSetsPrimaryColor = { FrontendStrings.format(
            FrontendStrings.uiPanelProfileThemesColorsSetByThemePrimary,
            ["theme": $0]
        ) }
        strings.profileThemeReset = FrontendStrings.uiPanelProfileThemesReset
        strings.profileThemeSaveFailed = FrontendStrings.uiNotificationToastThemeSaveFailed
        strings.profileThemeUseDefault = FrontendStrings.uiPanelProfileThemesUseDefault
        strings.profileTimeFormat = FrontendStrings.uiPanelProfileTimeFormatHeader
        strings.profileTimeFormat12 = L10n.NativeHome.Profile.timeFormat12
        strings.profileTimeFormat24 = L10n.NativeHome.Profile.timeFormat24
        strings.profileTimeFormatDescription = FrontendStrings.uiPanelProfileTimeFormatDescription
        strings.profileTimeZone = FrontendStrings.uiPanelConfigCoreSectionCoreCoreConfigTimeZone
        strings.profileTimeZoneDescription = FrontendStrings.uiPanelProfileTimeZoneDescription
        strings.profileTimeZoneLocal = { FrontendStrings.format(
            FrontendStrings.uiPanelProfileTimeZoneOptionsLocal,
            ["timezone": $0]
        ) }
        strings.profileTimeZoneServer = { FrontendStrings.format(
            FrontendStrings.uiPanelProfileTimeZoneOptionsServer,
            ["timezone": $0]
        ) }
        strings.profileUserPreferences = FrontendStrings.uiPanelProfileUserPreferencesHeader
        strings.profileUserPreferencesDescription = FrontendStrings.uiPanelProfileUserPreferencesDescription
        strings.profileUserPreferencesDetail = FrontendStrings.uiPanelProfileUserPreferencesDetail
        strings.profileYes = FrontendStrings.uiCommonYes
        return strings
    }
}
