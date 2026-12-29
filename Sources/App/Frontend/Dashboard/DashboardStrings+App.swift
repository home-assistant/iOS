import Shared

extension DashboardStrings {
    /// The dashboards' own words in the user's language, from the app's translations.
    static var app: DashboardStrings {
        var strings = DashboardStrings()
        strings.navigation = .app
        strings.ok = L10n.okLabel
        strings.cancel = L10n.cancelLabel
        strings.confirmAction = { FrontendStrings.format(
            FrontendStrings.uiPanelLovelaceCardsActionsActionConfirmation,
            ["action": $0]
        ) }
        strings.entityNotFound = FrontendStrings.uiCardCommonEntityNotFound
        strings.areaNotFound = FrontendStrings.uiComponentsTargetPickerAreaNotFound
        strings.details = FrontendStrings.uiNotificationToastDetails
        strings.run = FrontendStrings.uiCardServiceRun
        strings.press = FrontendStrings.uiCardButtonPress
        strings.moreInfoSettings = FrontendStrings.uiDialogsMoreInfoControlSettings
        strings.moreInfoMenu = FrontendStrings.uiCommonMenu
        strings.moreInfoAddTo = FrontendStrings.uiDialogsMoreInfoControlAddToItem
        strings.moreInfoDeviceInfo = FrontendStrings.uiPanelConfigDevicesDeviceInfoHeading
        strings.moreInfoRelated = FrontendStrings.uiDialogsMoreInfoControlRelated
        strings.moreInfoDetails = FrontendStrings.uiDialogsMoreInfoControlDetails
        strings.moreInfoServiceInfo = FrontendStrings.uiPanelConfigDevicesServiceInfoHeading
        strings.moreInfoDownloadSnapshot = FrontendStrings.uiDialogsMoreInfoControlCameraDownloadSnapshot
        strings.sirenMoreControls = FrontendStrings.uiComponentsSirenMoreControls
        strings.sirenTone = FrontendStrings.uiComponentsSirenTone
        strings.sirenVolume = FrontendStrings.uiComponentsSirenVolume
        strings.sirenDuration = FrontendStrings.uiComponentsSirenDuration
        strings.turnOn = L10n.Component.StateToggle.turnOn
        strings.turnOff = L10n.Component.StateToggle.turnOff
        strings.staleState = L10n.Watch.EntityDetails.stale
        strings.calendarUpcomingEvents = FrontendStrings.uiDialogsMoreInfoControlCalendarUpcomingEvents
        strings.calendarNoUpcomingEvents = FrontendStrings.uiDialogsMoreInfoControlCalendarNoEvents
        strings.calendarToday = FrontendStrings.uiComponentsCalendarToday
        strings.calendarTomorrow = FrontendStrings.uiComponentsSelectorsPeriodPeriodsTomorrow
        strings.calendarAllDay = FrontendStrings.uiComponentsCalendarEventAllDay
        strings.conversationOpenAssist = L10n.NativeHome.MoreInfo.Conversation.openAssist
        strings.climateTemperature = FrontendStrings.uiDialogsMoreInfoControlClimateTemperature
        strings.climateHumidity = FrontendStrings.uiDialogsMoreInfoControlClimateHumidity
        strings.climateHumidityTarget = FrontendStrings.uiCardClimateHumidityTarget
        strings.updateAutoUpdateTitle = FrontendStrings.uiDialogsMoreInfoControlUpdateAutoUpdateEnabledTitle
        strings.updateAutoUpdateText = FrontendStrings.uiDialogsMoreInfoControlUpdateAutoUpdateEnabledText
        strings.alarmDisarm = FrontendStrings.uiCardAlarmControlPanelDisarm
        strings.historyLoading = FrontendStrings.uiComponentsHistoryChartsLoadingHistory
        strings.statisticsLoading = FrontendStrings.uiComponentsStatisticsChartsLoadingStatistics
        strings.statisticsEmpty = FrontendStrings.uiComponentsStatisticsChartsNoStatisticsFound
        strings.statisticType = { type in
            switch type {
            case .change: FrontendStrings.uiComponentsStatisticsChartsStatisticTypesChange
            case .state: FrontendStrings.uiComponentsStatisticsChartsStatisticTypesState
            case .sum: FrontendStrings.uiComponentsStatisticsChartsStatisticTypesSum
            case .min: FrontendStrings.uiComponentsStatisticsChartsStatisticTypesMin
            case .max: FrontendStrings.uiComponentsStatisticsChartsStatisticTypesMax
            case .mean: FrontendStrings.uiComponentsStatisticsChartsStatisticTypesMean
            case .unknown: type.rawValue
            }
        }
        strings.distributionAddEntities = FrontendStrings.uiPanelLovelaceCardsDistributionAddEntities
        strings.distributionNoData = FrontendStrings.uiPanelLovelaceCardsDistributionNoData
        strings.distributionDomainMismatch = { FrontendStrings.format(
            FrontendStrings.uiPanelLovelaceCardsDistributionDomainMismatch,
            ["domains": $0]
        ) }
        strings.distributionDeviceClassMismatch = { FrontendStrings.format(
            FrontendStrings.uiPanelLovelaceCardsDistributionDeviceClassMismatch,
            ["classes": $0]
        ) }
        strings.legendMore = FrontendStrings.uiComponentsHistoryChartsExpandLegend
        strings.legendLess = FrontendStrings.uiComponentsHistoryChartsCollapseLegend
        strings.mapResetFocus = FrontendStrings.uiPanelLovelaceCardsMapResetFocus
        strings.configurationError = FrontendStrings.uiErrorsConfigConfigurationError
        strings.configurationWarning = FrontendStrings.uiErrorsConfigConfigurationWarning
        strings.todoList = with(TodoListCardStrings()) {
            $0.uncheckedItems = FrontendStrings.uiPanelLovelaceCardsTodoListUncheckedItems
            $0.noUncheckedItems = FrontendStrings.uiPanelLovelaceCardsTodoListNoUncheckedItems
            $0.checkedItems = FrontendStrings.uiPanelLovelaceCardsTodoListCheckedItems
            $0.noStatusItems = FrontendStrings.uiPanelLovelaceCardsTodoListNoStatusItems
            $0.clearItems = FrontendStrings.uiPanelLovelaceCardsTodoListClearItems
            $0.addItem = FrontendStrings.uiPanelLovelaceCardsTodoListAddItem
            $0.today = FrontendStrings.uiPanelLovelaceCardsTodoListToday
            $0.reorderItems = FrontendStrings.uiPanelLovelaceCardsTodoListReorderItems
            $0.exitReorderItems = FrontendStrings.uiPanelLovelaceCardsTodoListExitReorderItems
            $0.deleteItem = FrontendStrings.uiPanelLovelaceCardsTodoListDeleteItem
            $0.deleteConfirmTitle = FrontendStrings.uiPanelLovelaceCardsTodoListDeleteConfirmTitle
            $0.deleteConfirmText = { FrontendStrings.format(
                FrontendStrings.uiPanelLovelaceCardsTodoListDeleteConfirmText,
                ["number": $0]
            ) }
            $0.delete = FrontendStrings.uiCommonDelete
        }
        strings.calendarCard = with(CalendarCardStrings()) {
            $0.today = FrontendStrings.uiComponentsCalendarToday
            $0.allDay = L10n.NativeHome.Cards.Calendar.allDay
            $0.noEvents = L10n.NativeHome.Cards.Calendar.noEvents
            $0.addEvent = FrontendStrings.uiComponentsCalendarEventAdd
            $0.previous = FrontendStrings.uiPanelLovelaceComponentsEnergyPeriodSelectorPrevious
            $0.next = FrontendStrings.uiCommonNext
            $0.month = FrontendStrings.uiPanelLovelaceEditorCardCalendarViewsDayGridMonth
            $0.day = FrontendStrings.uiPanelLovelaceEditorCardCalendarViewsDayGridDay
            $0.list = FrontendStrings.uiPanelLovelaceEditorCardCalendarViewsListWeek
        }
        strings.timerList = with(TimerListCardStrings()) {
            $0.addTimer = FrontendStrings.uiComponentsTimerListAddTimer
            $0.noTimers = FrontendStrings.uiComponentsTimerListNoTimers
            $0.pausedName = { FrontendStrings.format(FrontendStrings.uiComponentsTimerListPausedName, ["name": $0]) }
            $0
                .finishedName = {
                    FrontendStrings.format(FrontendStrings.uiComponentsTimerListFinishedName, ["name": $0])
                }
            $0.addMinute = FrontendStrings.uiComponentsTimerListAddMinute
            $0.addMinuteShort = FrontendStrings.uiComponentsTimerListAddMinuteShort
            $0.pause = FrontendStrings.uiComponentsTimerListPause
            $0.resume = FrontendStrings.uiComponentsTimerListResume
            $0.cancel = FrontendStrings.uiComponentsTimerListCancel
            $0.remove = FrontendStrings.uiComponentsTimerListRemove
            $0.unavailable = FrontendStrings.stateDefaultUnavailable
            $0.start = FrontendStrings.uiComponentsTimerListStart
            $0.name = FrontendStrings.uiComponentsTimerListName
            $0.duration = FrontendStrings.uiComponentsHistoryChartsDuration
        }
        strings.moreInfoEditEntity = { domain in
            switch Domain(rawValue: domain) {
            case .automation: FrontendStrings.uiDialogsMoreInfoControlEditDomainAutomation
            case .script: FrontendStrings.uiDialogsMoreInfoControlEditDomainScript
            case .scene: FrontendStrings.uiDialogsMoreInfoControlEditDomainScene
            case .person: FrontendStrings.uiDialogsMoreInfoControlEditDomainPerson
            default: FrontendStrings.uiDialogsMoreInfoControlEdit
            }
        }
        strings.moreInfoEditFavorites = FrontendStrings.uiDialogsMoreInfoControlCoverEditMode
        strings.moreInfoResetFavorites = FrontendStrings.uiDialogsMoreInfoControlCoverResetFavorites
        strings.moreInfoCopyFavorites = FrontendStrings.uiDialogsMoreInfoControlCoverCopyFavorites
        strings.applyFavorites()
        strings.addToAutomations = FrontendStrings.uiDialogsMoreInfoControlAddToAutomationsHeading
        strings.addToScripts = FrontendStrings.uiDialogsMoreInfoControlAddToScriptsHeading
        strings.addToAppActions = FrontendStrings.uiDialogsMoreInfoControlAddToAppActions
        strings.addToNoActions = FrontendStrings.uiDialogsMoreInfoControlAddToNoActions
        strings.addToElement = { element in
            switch element {
            case .automationTrigger: FrontendStrings.uiDialogsMoreInfoControlAddToActionOptionsAutomationTrigger
            case .automationCondition: FrontendStrings.uiDialogsMoreInfoControlAddToActionOptionsAutomationCondition
            case .automationAction,
                 .scriptAction: FrontendStrings.uiDialogsMoreInfoControlAddToActionOptionsScriptAction
            }
        }
        strings.detailsCopied = FrontendStrings.uiCommonCopiedClipboard
        strings.relatedContext = FrontendStrings.uiDialogsMoreInfoControlContext
        strings.relatedFloor = FrontendStrings.uiDialogsMoreInfoControlFloor
        strings.relatedArea = FrontendStrings.uiComponentsRelatedItemsArea
        strings.relatedDevice = FrontendStrings.uiComponentsRelatedItemsDevice
        strings.relatedIntegration = FrontendStrings.uiComponentsRelatedItemsIntegration
        strings.settingsDelete = FrontendStrings.uiDialogsEntityRegistryEditorDelete
        strings.settingsDeleteConfirmation = { FrontendStrings.format(
            FrontendStrings.uiDialogsEntityRegistryEditorConfirmDelete,
            ["entity_name": $0]
        ) }
        strings.settingsVisibleDescription = FrontendStrings.uiDialogsEntityRegistryEditorHiddenExplanation
        strings.settingsUseDeviceAreaDescription = L10n.NativeHome.MoreInfo.Settings.useDeviceAreaDescription
        strings.settingsVoiceAssistants = FrontendStrings.uiPanelConfigDashboardVoiceAssistantsMain
        strings.settingsVoiceAssistantsDescription = FrontendStrings.uiDialogsEntityRegistryEditorNoAliases
        strings.settingsAddLabel = FrontendStrings.uiPanelConfigAutomationPickerBulkActionsAddLabel
        strings.settingsRestoreName = FrontendStrings.uiDialogsEntityRegistryEditorRestoreName
        strings.settingsMainEntity = { FrontendStrings.format(
            FrontendStrings.uiDialogsEntityRegistryEditorMainEntity,
            ["device": $0]
        ) }
        strings.settingsMainEntityDescription = FrontendStrings.uiDialogsEntityRegistryEditorMainEntityDescription
        strings.settingsType = FrontendStrings.uiDialogsEntityRegistryEditorType
        strings.settingsTypeDefault = { FrontendStrings.format(
            FrontendStrings.uiDialogsEntityRegistryEditorTypeDefault,
            ["type": $0]
        ) }
        strings.settingsUnitOfMeasurement = FrontendStrings.uiDialogsEntityRegistryEditorUnitOfMeasurement
        strings.settingsPrecision = FrontendStrings.uiDialogsEntityRegistryEditorPrecision
        strings.settingsPrecisionDefault = { FrontendStrings.format(
            FrontendStrings.uiDialogsEntityRegistryEditorPrecisionDefault,
            ["value": $0]
        ) }
        strings.settingsRestoreEntityId = FrontendStrings.uiDialogsEntityRegistryEditorRestoreEntityId
        strings.settingsUseDeviceAreaRequired = L10n.NativeHome.MoreInfo.Settings.useDeviceAreaRequired
        strings.settingsCopyEntityId = FrontendStrings.uiDialogsEntityRegistryEditorCopyEntityId
        strings.settingsEntityUnavailable = FrontendStrings.uiDialogsEntityRegistryEditorUnavailable
        strings.detailsEntity = FrontendStrings.uiDialogsMoreInfoControlEntity
        strings.detailsAttributes = FrontendStrings.uiDialogsMoreInfoControlAttributes
        strings.detailsEntityId = FrontendStrings.uiDialogsMoreInfoControlEntityId
        strings.detailsState = FrontendStrings.uiDialogsMoreInfoControlState
        strings.detailsLastChanged = FrontendStrings.uiDialogsMoreInfoControlLastChanged
        strings.detailsLastUpdated = FrontendStrings.uiDialogsMoreInfoControlLastUpdated
        strings.detailsYAML = FrontendStrings.uiDialogsMoreInfoControlToggleYamlMode
        strings.detailsCopy = L10n.NativeHome.MoreInfo.Details.copy
        strings.detailsNone = FrontendStrings.uiCommonNone
        strings.relatedEmpty = FrontendStrings.uiComponentsRelatedItemsNoRelatedFound
        strings.relatedKind = { DashboardRelatedKindText.text(for: $0) }
        strings.settingsName = FrontendStrings.uiDialogsEntityRegistryEditorName
        strings.settingsIcon = FrontendStrings.uiDialogsEntityRegistryEditorIcon
        strings.settingsEntityId = FrontendStrings.uiDialogsEntityRegistryEditorEntityId
        strings.settingsArea = FrontendStrings.uiComponentsRelatedItemsArea
        strings.settingsUseDeviceArea = FrontendStrings.uiDialogsEntityRegistryEditorUseDeviceArea
        strings.settingsEnabled = FrontendStrings.uiDialogsEntityRegistryEditorEnabledLabel
        strings.settingsVisible = FrontendStrings.uiDialogsEntityRegistryEditorVisibleLabel
        strings.settingsEnabledDescription = FrontendStrings.uiDialogsEntityRegistryEditorEnabledDescription
        strings.settingsDisabledBy = { FrontendStrings.format(
            FrontendStrings.uiDialogsEntityRegistryEditorEnabledCause,
            ["cause": $0]
        ) }
        strings.settingsUpdate = FrontendStrings.uiDialogsEntityRegistryEditorUpdate
        strings.settingsUnavailable = L10n.NativeHome.MoreInfo.Settings.unavailable
        strings.settingsFailed = L10n.NativeHome.MoreInfo.Settings.failed
        strings.logbookEmpty = FrontendStrings.uiComponentsLogbookEntriesNotFound
        strings.historyEmpty = FrontendStrings.uiComponentsHistoryChartsNoHistoryFound
        strings.logbookByUser = { FrontendStrings.format(FrontendStrings.uiComponentsLogbookCauseBy, ["name": $0]) }
        strings.logbookByAutomation = FrontendStrings.format(
            FrontendStrings.uiComponentsLogbookCauseByAutomation,
            ["name": ""]
        )
        strings.logbookByScript = FrontendStrings.format(FrontendStrings.uiComponentsLogbookCauseByScript, ["name": ""])
        strings.logbookByStateChange = FrontendStrings.format(
            FrontendStrings.uiComponentsLogbookCauseByStateChange,
            ["name": ""]
        )
        strings.logbookScheduled = FrontendStrings.uiComponentsLogbookCauseScheduled
        strings.logbookVia = { FrontendStrings.format(FrontendStrings.uiComponentsLogbookCauseVia, ["name": $0]) }
        strings.logbookHomeAssistantStarting = FrontendStrings.uiComponentsLogbookHomeassistantStarting
        strings.logbookHomeAssistantStopping = FrontendStrings.uiComponentsLogbookHomeassistantStopping
        strings.logbookManualEvent = FrontendStrings.uiPanelConfigAutomationEditorTriggersTypeEventLabel
        strings.logbookTriggered = FrontendStrings.uiComponentsLogbookAutomationTriggered
        strings.logbookRan = FrontendStrings.uiComponentsLogbookMessagesRan
        strings.logbookEventDetected = FrontendStrings.uiComponentsLogbookMessagesDetectedEventNoType
        strings.logbookPressed = FrontendStrings.uiComponentsLogbookMessagesPressed
        strings.logbookActivated = FrontendStrings.uiComponentsLogbookMessagesActivated
        strings.logbookScanned = FrontendStrings.uiComponentsLogbookMessagesScanned
        strings.logbookUpdated = FrontendStrings.uiComponentsLogbookMessagesUpdated
        strings.logbookSent = FrontendStrings.uiComponentsLogbookMessagesSent
        strings.logbookDetected = FrontendStrings.uiComponentsLogbookMessagesDetected
        strings.logbookTranscribed = FrontendStrings.uiComponentsLogbookMessagesTranscribed
        strings.logbookSpoke = FrontendStrings.uiComponentsLogbookMessagesSpoke
        strings.logbookResponded = FrontendStrings.uiComponentsLogbookMessagesResponded
        strings.logbookCommandSent = FrontendStrings.uiComponentsLogbookMessagesCommandSent
        strings.logbookDetailsTitle = FrontendStrings.uiDialogsLogbookDetailTitle
        strings.logbookDetailsState = FrontendStrings.uiDialogsLogbookDetailState
        strings.logbookDetailsEvent = FrontendStrings.uiDialogsLogbookDetailEvent
        strings.logbookDetailsTime = FrontendStrings.uiDialogsLogbookDetailTime
        strings.logbookDetailsWhatHappened = FrontendStrings.uiDialogsLogbookDetailWhatHappened
        strings.logbookDetailsNoCause = FrontendStrings.uiDialogsLogbookDetailNoKnownCause
        strings.logbookDetailsFailed = FrontendStrings.uiComponentsLogbookRetrievalError
        strings.createZone = FrontendStrings.uiDialogsMoreInfoControlPersonCreateZone
        strings.cardNotAvailable = L10n.NativeHome.UnsupportedCard.title
        strings.cardNotAvailableMessage = { L10n.NativeHome.UnsupportedCard.message($0) }
        strings.rowNotAvailable = L10n.NativeHome.UnsupportedRow.title
        strings.featureNotAvailable = { L10n.NativeHome.Unsupported.cardFeature($0) }
        strings.startingMessage = FrontendStrings.uiPanelLovelaceCardsStartingDescription
        strings.recoveryModeHeader = FrontendStrings.uiPanelLovelaceCardsRecoveryModeHeader
        strings.recoveryModeDescription = FrontendStrings.uiPanelLovelaceCardsRecoveryModeDescription
        strings.coverOpen = FrontendStrings.uiDialogsMoreInfoControlCoverOpen
        strings.coverStop = FrontendStrings.uiDialogsMoreInfoControlCoverStop
        strings.coverClose = FrontendStrings.uiCommonClose
        strings.mode = FrontendStrings.uiCardClimateMode
        strings.fanMode = L10n.NativeHome.MoreInfo.fanMode
        strings.preset = FrontendStrings.uiCardClimatePreset
        strings.humidifierState = FrontendStrings.uiDialogsMoreInfoControlState
        strings.source = FrontendStrings.uiPanelConfigBluetoothSource
        strings.effect = FrontendStrings.uiCardLightEffect
        strings.currentTemperature = L10n.NativeHome.MoreInfo.currentTemperature
        strings.currentHumidity = L10n.NativeHome.MoreInfo.currentHumidity
        strings.vacuumStart = FrontendStrings.uiDialogsMoreInfoControlVacuumStart
        strings.vacuumPause = FrontendStrings.uiDialogsMoreInfoControlVacuumPause
        strings.vacuumStop = FrontendStrings.uiDialogsMoreInfoControlVacuumStop
        strings.vacuumLocate = FrontendStrings.uiDialogsMoreInfoControlVacuumLocate
        strings.vacuumCleanSpot = FrontendStrings.uiDialogsMoreInfoControlVacuumCleanSpot
        strings.automationLastTriggered = FrontendStrings.uiDialogsMoreInfoControlScriptLastTriggered
        strings.automationTrigger = FrontendStrings.uiCardAutomationTrigger
        strings.counterIncrement = FrontendStrings.uiCardCounterActionsIncrement
        strings.counterDecrement = FrontendStrings.uiCardCounterActionsDecrement
        strings.counterReset = FrontendStrings.uiCardCounterActionsReset
        strings.sunRising = FrontendStrings.uiDialogsMoreInfoControlSunRising
        strings.sunSetting = FrontendStrings.uiDialogsMoreInfoControlSunSetting
        strings.sunElevation = FrontendStrings.uiDialogsMoreInfoControlSunElevation
        strings.sunAzimuth = FrontendStrings.uiDialogsMoreInfoControlSunAzimuth
        strings.remoteActivity = FrontendStrings.uiDialogsMoreInfoControlRemoteActivity
        strings.scriptIdle = FrontendStrings.uiCardScriptIdle
        strings.scriptRunningSingle = FrontendStrings.uiCardScriptRunningSingle
        strings.scriptRunningParallel = { FrontendStrings.format(
            FrontendStrings.uiCardScriptRunningParallel,
            ["active": $0]
        ) }
        strings
            .scriptRunningQueued = { FrontendStrings.format(FrontendStrings.uiCardScriptRunningQueued, ["queued": $0]) }
        strings.scriptCancel = FrontendStrings.uiCardScriptCancel
        strings.scriptCancelAll = FrontendStrings.uiCardScriptCancelAll
        strings.scriptRun = FrontendStrings.uiCardServiceRun
        strings.scriptRunScript = FrontendStrings.uiCardScriptRunScript
        strings.form = .app
        strings.toggleEntity = { FrontendStrings.format(
            FrontendStrings.uiComponentsEntityEntityToggleToggle,
            ["name": $0]
        ) }
        strings.turnEntityOn = { FrontendStrings.format(
            FrontendStrings.uiComponentsEntityEntityToggleTurnOn,
            ["name": $0]
        ) }
        strings.turnEntityOff = { FrontendStrings.format(
            FrontendStrings.uiComponentsEntityEntityToggleTurnOff,
            ["name": $0]
        ) }
        strings.vacuumCleanAreas = FrontendStrings.uiDialogsMoreInfoControlVacuumCleanAreas
        strings.vacuumStartCleaningAreas = FrontendStrings.uiDialogsMoreInfoControlVacuumStartCleaningAreas
        strings.vacuumNoAreasHeader = FrontendStrings.uiDialogsMoreInfoControlVacuumNoAreasHeader
        strings.vacuumNoAreasText = FrontendStrings.uiDialogsMoreInfoControlVacuumNoAreasText
        strings.vacuumNoAreasTextNonAdmin = FrontendStrings.uiDialogsMoreInfoControlVacuumNoAreasTextNonAdmin
        strings.vacuumConfigure = FrontendStrings.uiDialogsMoreInfoControlVacuumConfigure
        strings.vacuumConfigureAreaMapping = FrontendStrings.uiDialogsMoreInfoControlVacuumConfigureAreaMapping
        strings.vacuumCleanAreasOrderHint = FrontendStrings.uiDialogsMoreInfoControlVacuumCleanAreasOrderHint
        strings.vacuumOtherAreas = FrontendStrings.uiDialogsMoreInfoControlVacuumOtherAreas
        strings.vacuumReturnHome = FrontendStrings.uiDialogsMoreInfoControlVacuumReturnHome
        strings.vacuumStartPause = FrontendStrings.uiDialogsMoreInfoControlVacuumStartPause
        strings.mediaSoundMode = FrontendStrings.uiCardMediaPlayerSoundMode
        strings.weatherAirPressure = FrontendStrings.uiCardWeatherAttributesAirPressure
        strings.weatherHumidity = FrontendStrings.uiCardWeatherAttributesHumidity
        strings.weatherWindSpeed = FrontendStrings.uiCardWeatherAttributesWindSpeed
        strings.weatherVisibility = FrontendStrings.uiCardWeatherAttributesVisibility
        strings.weatherForecast = FrontendStrings.uiCardWeatherForecast
        strings.weatherDaily = FrontendStrings.uiCardWeatherDaily
        strings.weatherTwiceDaily = FrontendStrings.uiCardWeatherTwiceDaily
        strings.weatherHourly = FrontendStrings.uiCardWeatherHourly
        strings.weatherDay = FrontendStrings.uiCardWeatherDay
        strings.weatherNight = FrontendStrings.uiCardWeatherNight
        strings.weatherCardinalDirection = { DashboardWindDirectionText.text(for: $0) }
        strings.lawnMowerStart = FrontendStrings.uiDialogsMoreInfoControlLawnMowerStartMowing
        strings.lawnMowerPause = FrontendStrings.uiDialogsMoreInfoControlLawnMowerPause
        strings.lawnMowerStop = FrontendStrings.uiDialogsMoreInfoControlLawnMowerStop
        strings.lawnMowerDock = FrontendStrings.uiDialogsMoreInfoControlLawnMowerDock
        strings.coverOpenLabel = FrontendStrings.uiCardCoverOpenCover
        strings.coverStopLabel = FrontendStrings.uiCardCoverStopCover
        strings.coverCloseLabel = FrontendStrings.uiCardCoverCloseCover
        strings.coverOpenTiltLabel = FrontendStrings.uiCardCoverOpenTiltCover
        strings.coverCloseTiltLabel = FrontendStrings.uiCardCoverCloseTiltCover
        strings.coverPosition = FrontendStrings.uiCardCoverPosition
        strings.coverTiltPosition = FrontendStrings.uiCardCoverTiltPosition
        strings.coverRequested = { FrontendStrings.format(
            FrontendStrings.uiDialogsMoreInfoControlCoverRequested,
            ["value": $0]
        ) }
        strings.coverRequestedOpen = FrontendStrings.uiDialogsMoreInfoControlCoverRequestedOpen
        strings.coverRequestedClosed = FrontendStrings.uiDialogsMoreInfoControlCoverRequestedClosed
        strings.coverCurrently = { FrontendStrings.format(
            FrontendStrings.uiDialogsMoreInfoControlCoverCurrently,
            ["value": $0]
        ) }
        strings.coverCurrentlyUnknown = FrontendStrings.uiDialogsMoreInfoControlCoverCurrentlyUnknown
        strings.coverOpensOnRelease = FrontendStrings.uiDialogsMoreInfoControlCoverOpensOnRelease
        strings.coverClosesOnRelease = FrontendStrings.uiDialogsMoreInfoControlCoverClosesOnRelease
        strings.coverSetPosition = { FrontendStrings.format(
            FrontendStrings.uiDialogsMoreInfoControlCoverFavoritePositionSet,
            ["value": $0]
        ) }
        strings.coverSetTiltPosition = { FrontendStrings.format(
            FrontendStrings.uiDialogsMoreInfoControlCoverFavoriteTiltPositionSet,
            ["value": $0]
        ) }
        strings.updateInstalledVersion = FrontendStrings.uiPanelMarketplaceColumnInstalledVersion
        strings.updateLatestVersion = L10n.NativeHome.MoreInfo.Update.latestVersion
        strings.updateBackup = FrontendStrings.uiPanelConfigAppsDashboardUpdateAvailableCreateBackupApp
        // Covers, valves and actions: the features under a tile.
        strings.valveOpenLabel = FrontendStrings.uiCardValveOpenValve
        strings.valveCloseLabel = FrontendStrings.uiCardValveCloseValve
        strings.valveStopLabel = FrontendStrings.uiCardValveStopValve
        strings.coverFavoritePositions = FrontendStrings.uiPanelLovelaceEditorFeaturesTypesCoverPositionFavoriteLabel
        strings.coverFavoriteTiltPositions = FrontendStrings.uiPanelLovelaceEditorFeaturesTypesCoverTiltFavoriteLabel
        strings.valveFavoritePositions = FrontendStrings.uiPanelLovelaceEditorFeaturesTypesValvePositionFavoriteLabel
        strings.updateSkip = FrontendStrings.uiDialogsMoreInfoControlUpdateSkip
        strings.updateInstall = FrontendStrings.uiDialogsMoreInfoControlUpdateInstall
        strings.updateBackupTitle = FrontendStrings.uiDialogsUpdateBackupTitle
        strings.updateBackupText = FrontendStrings.uiDialogsUpdateBackupText
        strings.updateBackupCreate = FrontendStrings.uiDialogsUpdateBackupCreate
        strings.updateBackupNo = FrontendStrings.uiCommonNo
        strings.dateSetSetDate = FrontendStrings.uiCardDateSetDate
        strings.dateSetPickerTitle = FrontendStrings.uiDialogsDatePickerTitle
        strings.dateSetToday = FrontendStrings.uiDialogsDatePickerToday
        strings.mediaTurnOn = FrontendStrings.uiCardMediaPlayerTurnOn
        strings.mediaTurnOff = FrontendStrings.uiCardMediaPlayerTurnOff
        strings.mediaPlay = FrontendStrings.uiCardMediaPlayerMediaPlay
        strings.mediaPause = FrontendStrings.uiCardMediaPlayerMediaPause
        strings.mediaStop = FrontendStrings.uiCardMediaPlayerMediaStop
        strings.mediaNextTrack = FrontendStrings.uiCardMediaPlayerMediaNextTrack
        strings.mediaPreviousTrack = FrontendStrings.uiCardMediaPlayerMediaPreviousTrack
        strings.mediaShuffle = FrontendStrings.uiCardMediaPlayerShuffle
        strings.mediaRepeat = FrontendStrings.uiCardMediaPlayerRepeatSet
        strings.mediaVolumeDown = FrontendStrings.uiCardMediaPlayerVolumeDown
        strings.mediaVolumeUp = FrontendStrings.uiCardMediaPlayerVolumeUp
        strings.mediaVolumeMute = FrontendStrings.uiCardMediaPlayerVolumeMute
        strings.mediaBrowse = FrontendStrings.uiCardMediaPlayerBrowseMedia
        strings.mediaJoin = FrontendStrings.uiCardMediaPlayerJoin
        strings.alarmModeHome = FrontendStrings.uiCardAlarmControlPanelModesArmedHome
        strings.alarmModeAway = FrontendStrings.uiCardAlarmControlPanelModesArmedAway
        strings.alarmModeNight = FrontendStrings.uiCardAlarmControlPanelModesArmedNight
        strings.alarmModeVacation = FrontendStrings.uiCardAlarmControlPanelModesArmedVacation
        strings.alarmModeCustomBypass = FrontendStrings.uiCardAlarmControlPanelModesArmedCustomBypass
        strings.alarmModeDisarmed = FrontendStrings.uiCardAlarmControlPanelModesDisarmed
        strings.fanSpeedLow = FrontendStrings.uiCardFanSpeedLow
        strings.fanSpeedMedium = FrontendStrings.uiCardFanSpeedMedium
        strings.fanSpeedHigh = FrontendStrings.uiCardFanSpeedHigh
        strings.waterHeaterTarget = FrontendStrings.uiCardClimateTarget
        strings.history = FrontendStrings.uiDialogsMoreInfoControlHistory
        strings.activity = FrontendStrings.uiDialogsMoreInfoControlLawnMowerActivity
        strings.showMore = FrontendStrings.uiDialogsMoreInfoControlShowMore
        strings.historyAggregate = FrontendStrings.uiDialogsMoreInfoControlAggregate
        strings.lightFavoriteColor = { FrontendStrings.format(
            FrontendStrings.uiDialogsMoreInfoControlLightFavoriteColorSet,
            ["number": $0]
        ) }
        strings.alarmEnterCode = FrontendStrings.uiDialogsEnterCodeTitle
        strings.alarmCode = FrontendStrings.uiCardAlarmControlPanelCode
        strings.hvacModeName = { ClimateHvacMode.localizedTitle(forMode: $0) }
        strings.hvacActionName = { action in
            switch action {
            case ClimateHvacAction.idle.rawValue:
                return CoreStrings.componentClimateEntityComponentStateAttributesHvacActionStateIdle
            case ClimateHvacAction.off.rawValue:
                return CoreStrings.componentClimateEntityComponentStateAttributesHvacActionStateOff
            default:
                return ClimateControlState.displayName(forMode: action)
            }
        }
        strings.repairsTitle = FrontendStrings.uiPanelConfigRepairsCaption
        strings.repairsCount = { count in
            count == 0
                ? FrontendStrings.uiCardRepairsNoIssues
                : FrontendStrings.format(FrontendStrings.uiCardRepairsCountIssues, ["count": count])
        }
        strings.updatesTitle = FrontendStrings.uiPanelConfigUpdatesCaption
        strings.updatesCount = { count in
            count == 0
                ? FrontendStrings.uiCardUpdatesNoUpdates
                : FrontendStrings.format(FrontendStrings.uiCardUpdatesCountUpdates, ["count": count])
        }
        strings.discoveredDevicesTitle = FrontendStrings.uiCardDiscoveredDevicesTitle
        strings.discoveredDevicesCount = { count in
            count == 0
                ? FrontendStrings.uiCardDiscoveredDevicesNoDevices
                : FrontendStrings.format(FrontendStrings.uiCardDiscoveredDevicesCountDevices, ["count": count])
        }
        strings.summaryText = { DashboardHomeSummaryText.text(for: $0) }
        strings.home = .app
        strings.applyFeatureStrings()
        return strings
    }

    /// The words of the features under a tile.
    private mutating func applyFeatureStrings() {
        mediaVolume = FrontendStrings.uiCardMediaPlayerVolume
        mediaVolumeMuteOn = FrontendStrings.uiCardMediaPlayerMediaVolumeMute
        mediaVolumeMuteOff = FrontendStrings.uiCardMediaPlayerMediaVolumeUnmute
        lightHue = FrontendStrings.uiPanelLovelaceEditorFeaturesTypesLightColorControlsListHue
        lightSaturation = FrontendStrings.uiPanelLovelaceEditorFeaturesTypesLightColorControlsListSaturation
        lightColorTemperature = FrontendStrings.uiCardLightColorTemperature
        fanOscillate = FrontendStrings.uiCardFanOscillate
        yes = L10n.yesLabel
        no = L10n.noLabel
        timerStart = L10n.Component.Timer.start
        timerRestart = FrontendStrings.uiCardTimerActionsRestart
        timerPause = L10n.Component.Timer.pause
        timerCancel = L10n.Component.Timer.cancel
        timerFinish = L10n.Component.Timer.finish
        timerPresets = FrontendStrings.uiCardTimerPresets
        timerStartPreset = { FrontendStrings.format(
            FrontendStrings.uiDialogsMoreInfoControlTimerPresetSet,
            ["value": $0]
        ) }
        forecastEmpty = FrontendStrings.uiPanelLovelaceEditorFeaturesTypesTemperatureForecastNoForecast
        areaControl = { control, isOn in
            switch control {
            case .light: isOn ? FrontendStrings.uiCardFeaturesAreaControlsLightOn : FrontendStrings
                .uiCardFeaturesAreaControlsLightOff
            case .fan: isOn ? FrontendStrings.uiCardFeaturesAreaControlsFanOn : FrontendStrings
                .uiCardFeaturesAreaControlsFanOff
            case .switch: isOn ? FrontendStrings.uiCardFeaturesAreaControlsSwitchOn : FrontendStrings
                .uiCardFeaturesAreaControlsSwitchOff
            case .coverAwning: isOn ? FrontendStrings.uiCardFeaturesAreaControlsCoverAwningOn : FrontendStrings
                .uiCardFeaturesAreaControlsCoverAwningOff
            case .coverBlind: isOn ? FrontendStrings.uiCardFeaturesAreaControlsCoverBlindOn : FrontendStrings
                .uiCardFeaturesAreaControlsCoverBlindOff
            case .coverCurtain: isOn ? FrontendStrings.uiCardFeaturesAreaControlsCoverCurtainOn : FrontendStrings
                .uiCardFeaturesAreaControlsCoverCurtainOff
            case .coverDamper: isOn ? FrontendStrings.uiCardFeaturesAreaControlsCoverDamperOn : FrontendStrings
                .uiCardFeaturesAreaControlsCoverDamperOff
            case .coverDoor: isOn ? FrontendStrings.uiCardFeaturesAreaControlsCoverDoorOn : FrontendStrings
                .uiCardFeaturesAreaControlsCoverDoorOff
            case .coverGarage: isOn ? FrontendStrings.uiCardFeaturesAreaControlsCoverGarageOn : FrontendStrings
                .uiCardFeaturesAreaControlsCoverGarageOff
            case .coverGate: isOn ? FrontendStrings.uiCardFeaturesAreaControlsCoverGateOn : FrontendStrings
                .uiCardFeaturesAreaControlsCoverGateOff
            case .coverShade: isOn ? FrontendStrings.uiCardFeaturesAreaControlsCoverShadeOn : FrontendStrings
                .uiCardFeaturesAreaControlsCoverShadeOff
            case .coverShutter: isOn ? FrontendStrings.uiCardFeaturesAreaControlsCoverShutterOn : FrontendStrings
                .uiCardFeaturesAreaControlsCoverShutterOff
            case .coverWindow: isOn ? FrontendStrings.uiCardFeaturesAreaControlsCoverWindowOn : FrontendStrings
                .uiCardFeaturesAreaControlsCoverWindowOff
            }
        }
    }
}
