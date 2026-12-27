import Shared

extension DashboardStrings {
    /// The dashboards' own words in the user's language, from the app's translations.
    static var app: DashboardStrings {
        var strings = DashboardStrings()
        strings.navigation = .app
        strings.ok = L10n.okLabel
        strings.cancel = L10n.cancelLabel
        strings.confirmAction = { L10n.NativeHome.Confirmation.action($0) }
        strings.entityNotFound = L10n.NativeHome.entityNotFound
        strings.areaNotFound = L10n.NativeHome.Area.notFound
        strings.details = L10n.NativeHome.Tile.details
        strings.run = L10n.NativeHome.MoreInfo.run
        strings.press = L10n.NativeHome.MoreInfo.press
        strings.moreInfoSettings = L10n.NativeHome.MoreInfo.settings
        strings.moreInfoMenu = L10n.NativeHome.MoreInfo.menu
        strings.moreInfoAddTo = L10n.NativeHome.MoreInfo.addTo
        strings.moreInfoDeviceInfo = L10n.NativeHome.MoreInfo.deviceInfo
        strings.moreInfoRelated = L10n.NativeHome.MoreInfo.related
        strings.moreInfoDetails = L10n.NativeHome.MoreInfo.details
        strings.moreInfoServiceInfo = L10n.NativeHome.MoreInfo.serviceInfo
        strings.moreInfoDownloadSnapshot = L10n.NativeHome.MoreInfo.downloadSnapshot
        strings.sirenMoreControls = L10n.NativeHome.MoreInfo.Siren.moreControls
        strings.sirenTone = L10n.NativeHome.MoreInfo.Siren.tone
        strings.sirenVolume = L10n.NativeHome.MoreInfo.Siren.volume
        strings.sirenDuration = L10n.NativeHome.MoreInfo.Siren.duration
        strings.turnOn = L10n.Component.StateToggle.turnOn
        strings.turnOff = L10n.Component.StateToggle.turnOff
        strings.staleState = L10n.Watch.EntityDetails.stale
        strings.calendarUpcomingEvents = L10n.NativeHome.MoreInfo.Calendar.upcomingEvents
        strings.calendarNoUpcomingEvents = L10n.NativeHome.MoreInfo.Calendar.noEvents
        strings.calendarToday = L10n.NativeHome.Calendar.today
        strings.calendarTomorrow = L10n.NativeHome.MoreInfo.Calendar.tomorrow
        strings.calendarAllDay = L10n.NativeHome.Calendar.allDay
        strings.conversationOpenAssist = L10n.NativeHome.MoreInfo.Conversation.openAssist
        strings.climateTemperature = L10n.NativeHome.MoreInfo.Climate.temperature
        strings.climateHumidity = L10n.NativeHome.MoreInfo.Climate.humidity
        strings.climateHumidityTarget = L10n.NativeHome.MoreInfo.Climate.humidityTarget
        strings.updateAutoUpdateTitle = L10n.NativeHome.MoreInfo.Update.AutoUpdate.title
        strings.updateAutoUpdateText = L10n.NativeHome.MoreInfo.Update.AutoUpdate.text
        strings.alarmDisarm = L10n.NativeHome.MoreInfo.Alarm.disarm
        strings.historyLoading = L10n.NativeHome.Cards.History.loading
        strings.statisticsLoading = L10n.NativeHome.Cards.Statistics.loading
        strings.statisticsEmpty = L10n.NativeHome.Cards.Statistics.empty
        strings.statisticType = { type in
            switch type {
            case .change: L10n.NativeHome.Cards.Statistics.StatType.change
            case .state: L10n.NativeHome.Cards.Statistics.StatType.state
            case .sum: L10n.NativeHome.Cards.Statistics.StatType.sum
            case .min: L10n.NativeHome.Cards.Statistics.StatType.min
            case .max: L10n.NativeHome.Cards.Statistics.StatType.max
            case .mean: L10n.NativeHome.Cards.Statistics.StatType.mean
            case .unknown: type.rawValue
            }
        }
        strings.distributionAddEntities = L10n.NativeHome.Cards.Distribution.addEntities
        strings.distributionNoData = L10n.NativeHome.Cards.Distribution.noData
        strings.distributionDomainMismatch = { L10n.NativeHome.Cards.Distribution.domainMismatch($0) }
        strings.distributionDeviceClassMismatch = { L10n.NativeHome.Cards.Distribution.deviceClassMismatch($0) }
        strings.legendMore = L10n.NativeHome.Cards.Legend.more
        strings.legendLess = L10n.NativeHome.Cards.Legend.less
        strings.mapResetFocus = L10n.NativeHome.Map.resetFocus
        strings.configurationError = L10n.NativeHome.Cards.Error.config
        strings.configurationWarning = L10n.NativeHome.Cards.Error.configWarning
        strings.todoList = with(TodoListCardStrings()) {
            $0.uncheckedItems = L10n.NativeHome.Cards.TodoList.active
            $0.noUncheckedItems = L10n.NativeHome.Cards.TodoList.noActive
            $0.checkedItems = L10n.NativeHome.Cards.TodoList.completed
            $0.noStatusItems = L10n.NativeHome.Cards.TodoList.noStatus
            $0.clearItems = L10n.NativeHome.Cards.TodoList.clearItems
            $0.addItem = L10n.NativeHome.Cards.TodoList.addItem
            $0.today = L10n.NativeHome.Cards.TodoList.today
            $0.reorderItems = L10n.NativeHome.Cards.TodoList.reorder
            $0.exitReorderItems = L10n.NativeHome.Cards.TodoList.exitReorder
            $0.deleteItem = L10n.NativeHome.Cards.TodoList.deleteItem
            $0.deleteConfirmTitle = L10n.NativeHome.Cards.TodoList.deleteConfirmTitle
            $0.deleteConfirmText = { L10n.NativeHome.Cards.TodoList.deleteConfirmText($0) }
            $0.delete = L10n.NativeHome.Cards.TodoList.delete
        }
        strings.calendarCard = with(CalendarCardStrings()) {
            $0.today = L10n.NativeHome.Cards.Calendar.today
            $0.allDay = L10n.NativeHome.Cards.Calendar.allDay
            $0.noEvents = L10n.NativeHome.Cards.Calendar.noEvents
            $0.addEvent = L10n.NativeHome.Cards.Calendar.addEvent
            $0.previous = L10n.NativeHome.Cards.Calendar.previous
            $0.next = L10n.NativeHome.Cards.Calendar.next
            $0.month = L10n.NativeHome.Cards.Calendar.month
            $0.day = L10n.NativeHome.Cards.Calendar.day
            $0.list = L10n.NativeHome.Cards.Calendar.list
        }
        strings.timerList = with(TimerListCardStrings()) {
            $0.addTimer = L10n.NativeHome.Cards.TimerList.addTimer
            $0.noTimers = L10n.NativeHome.Cards.TimerList.noTimers
            $0.pausedName = { L10n.NativeHome.Cards.TimerList.pausedName($0) }
            $0.finishedName = { L10n.NativeHome.Cards.TimerList.finishedName($0) }
            $0.addMinute = L10n.NativeHome.Cards.TimerList.addMinute
            $0.addMinuteShort = L10n.NativeHome.Cards.TimerList.addMinuteShort
            $0.pause = L10n.NativeHome.Cards.TimerList.pause
            $0.resume = L10n.NativeHome.Cards.TimerList.resume
            $0.cancel = L10n.NativeHome.Cards.TimerList.cancel
            $0.remove = L10n.NativeHome.Cards.TimerList.remove
            $0.unavailable = L10n.NativeHome.Cards.TimerList.unavailable
            $0.start = L10n.NativeHome.Cards.TimerList.start
            $0.name = L10n.NativeHome.Cards.TimerList.name
            $0.duration = L10n.NativeHome.Cards.TimerList.duration
        }
        strings.moreInfoEditEntity = { domain in
            switch Domain(rawValue: domain) {
            case .automation: L10n.NativeHome.MoreInfo.Edit.automation
            case .script: L10n.NativeHome.MoreInfo.Edit.script
            case .scene: L10n.NativeHome.MoreInfo.Edit.scene
            case .person: L10n.NativeHome.MoreInfo.Edit.person
            default: L10n.NativeHome.MoreInfo.Edit.entity
            }
        }
        strings.moreInfoEditFavorites = L10n.NativeHome.MoreInfo.Favorites.edit
        strings.moreInfoResetFavorites = L10n.NativeHome.MoreInfo.Favorites.reset
        strings.moreInfoCopyFavorites = L10n.NativeHome.MoreInfo.Favorites.copy
        strings.applyFavorites()
        strings.addToAutomations = L10n.NativeHome.MoreInfo.AddTo.automations
        strings.addToScripts = L10n.NativeHome.MoreInfo.AddTo.scripts
        strings.addToAppActions = L10n.NativeHome.MoreInfo.AddTo.appActions
        strings.addToNoActions = L10n.NativeHome.MoreInfo.AddTo.noActions
        strings.addToElement = { element in
            switch element {
            case .automationTrigger: L10n.NativeHome.MoreInfo.AddTo.newTrigger
            case .automationCondition: L10n.NativeHome.MoreInfo.AddTo.newCondition
            case .automationAction, .scriptAction: L10n.NativeHome.MoreInfo.AddTo.newAction
            }
        }
        strings.detailsCopied = L10n.NativeHome.MoreInfo.Details.copied
        strings.relatedContext = L10n.NativeHome.MoreInfo.Related.context
        strings.relatedFloor = L10n.NativeHome.MoreInfo.Related.floor
        strings.relatedArea = L10n.NativeHome.MoreInfo.Related.area
        strings.relatedDevice = L10n.NativeHome.MoreInfo.Related.device
        strings.relatedIntegration = L10n.NativeHome.MoreInfo.Related.integration
        strings.settingsDelete = L10n.NativeHome.MoreInfo.Settings.delete
        strings.settingsDeleteConfirmation = { L10n.NativeHome.MoreInfo.Settings.deleteConfirmation($0) }
        strings.settingsVisibleDescription = L10n.NativeHome.MoreInfo.Settings.visibleDescription
        strings.settingsUseDeviceAreaDescription = L10n.NativeHome.MoreInfo.Settings.useDeviceAreaDescription
        strings.settingsVoiceAssistants = L10n.NativeHome.MoreInfo.Settings.voiceAssistants
        strings.settingsVoiceAssistantsDescription = L10n.NativeHome.MoreInfo.Settings.voiceAssistantsDescription
        strings.settingsAddLabel = L10n.NativeHome.MoreInfo.Settings.addLabel
        strings.settingsRestoreName = L10n.NativeHome.MoreInfo.Settings.restoreName
        strings.settingsMainEntity = { L10n.NativeHome.MoreInfo.Settings.mainEntity($0) }
        strings.settingsMainEntityDescription = L10n.NativeHome.MoreInfo.Settings.mainEntityDescription
        strings.settingsType = L10n.NativeHome.MoreInfo.Settings.type
        strings.settingsTypeDefault = { L10n.NativeHome.MoreInfo.Settings.typeDefault($0) }
        strings.settingsUnitOfMeasurement = L10n.NativeHome.MoreInfo.Settings.unitOfMeasurement
        strings.settingsPrecision = L10n.NativeHome.MoreInfo.Settings.precision
        strings.settingsPrecisionDefault = { L10n.NativeHome.MoreInfo.Settings.precisionDefault($0) }
        strings.settingsRestoreEntityId = L10n.NativeHome.MoreInfo.Settings.restoreEntityId
        strings.settingsUseDeviceAreaRequired = L10n.NativeHome.MoreInfo.Settings.useDeviceAreaRequired
        strings.settingsCopyEntityId = L10n.NativeHome.MoreInfo.Settings.copyEntityId
        strings.settingsEntityUnavailable = L10n.NativeHome.MoreInfo.Settings.entityUnavailable
        strings.detailsEntity = L10n.NativeHome.MoreInfo.Details.entity
        strings.detailsAttributes = L10n.NativeHome.MoreInfo.Details.attributes
        strings.detailsEntityId = L10n.NativeHome.MoreInfo.Details.entityId
        strings.detailsState = L10n.NativeHome.MoreInfo.Details.state
        strings.detailsLastChanged = L10n.NativeHome.MoreInfo.Details.lastChanged
        strings.detailsLastUpdated = L10n.NativeHome.MoreInfo.Details.lastUpdated
        strings.detailsYAML = L10n.NativeHome.MoreInfo.Details.yaml
        strings.detailsCopy = L10n.NativeHome.MoreInfo.Details.copy
        strings.detailsNone = L10n.NativeHome.MoreInfo.Details.none
        strings.relatedEmpty = L10n.NativeHome.MoreInfo.Related.empty
        strings.relatedKind = { DashboardRelatedKindText.text(for: $0) }
        strings.settingsName = L10n.NativeHome.MoreInfo.Settings.name
        strings.settingsIcon = L10n.NativeHome.MoreInfo.Settings.icon
        strings.settingsEntityId = L10n.NativeHome.MoreInfo.Settings.entityId
        strings.settingsArea = L10n.NativeHome.MoreInfo.Settings.area
        strings.settingsUseDeviceArea = L10n.NativeHome.MoreInfo.Settings.useDeviceArea
        strings.settingsEnabled = L10n.NativeHome.MoreInfo.Settings.enabled
        strings.settingsVisible = L10n.NativeHome.MoreInfo.Settings.visible
        strings.settingsEnabledDescription = L10n.NativeHome.MoreInfo.Settings.enabledDescription
        strings.settingsDisabledBy = { L10n.NativeHome.MoreInfo.Settings.disabledBy($0) }
        strings.settingsUpdate = L10n.NativeHome.MoreInfo.Settings.update
        strings.settingsUnavailable = L10n.NativeHome.MoreInfo.Settings.unavailable
        strings.settingsFailed = L10n.NativeHome.MoreInfo.Settings.failed
        strings.logbookEmpty = L10n.NativeHome.Logbook.empty
        strings.historyEmpty = L10n.NativeHome.History.noHistory
        let logbook = L10n.NativeHome.Logbook.self
        strings.logbookByUser = { logbook.byUser($0) }
        strings.logbookByAutomation = logbook.byAutomation
        strings.logbookByScript = logbook.byScript
        strings.logbookByStateChange = logbook.byStateChange
        strings.logbookScheduled = logbook.scheduled
        strings.logbookVia = { logbook.via($0) }
        strings.logbookHomeAssistantStarting = logbook.homeAssistantStarting
        strings.logbookHomeAssistantStopping = logbook.homeAssistantStopping
        strings.logbookManualEvent = logbook.manualEvent
        strings.logbookTriggered = logbook.triggered
        strings.logbookRan = logbook.ran
        strings.logbookEventDetected = logbook.eventDetected
        strings.logbookPressed = logbook.pressed
        strings.logbookActivated = logbook.activated
        strings.logbookScanned = logbook.scanned
        strings.logbookUpdated = logbook.updated
        strings.logbookSent = logbook.sent
        strings.logbookDetected = logbook.detected
        strings.logbookTranscribed = logbook.transcribed
        strings.logbookSpoke = logbook.spoke
        strings.logbookResponded = logbook.responded
        strings.logbookCommandSent = logbook.commandSent
        strings.logbookDetailsTitle = logbook.Details.title
        strings.logbookDetailsState = logbook.Details.state
        strings.logbookDetailsEvent = logbook.Details.event
        strings.logbookDetailsTime = logbook.Details.time
        strings.logbookDetailsWhatHappened = logbook.Details.whatHappened
        strings.logbookDetailsNoCause = logbook.Details.noCause
        strings.logbookDetailsFailed = logbook.Details.failed
        strings.createZone = L10n.NativeHome.MoreInfo.createZone
        strings.cardNotAvailable = L10n.NativeHome.UnsupportedCard.title
        strings.cardNotAvailableMessage = { L10n.NativeHome.UnsupportedCard.message($0) }
        strings.rowNotAvailable = L10n.NativeHome.UnsupportedRow.title
        strings.featureNotAvailable = { L10n.NativeHome.Unsupported.cardFeature($0) }
        strings.startingMessage = L10n.NativeHome.Starting.message
        strings.recoveryModeHeader = L10n.NativeHome.RecoveryMode.header
        strings.recoveryModeDescription = L10n.NativeHome.RecoveryMode.description
        strings.coverOpen = L10n.NativeHome.Cover.open
        strings.coverStop = L10n.NativeHome.Cover.stop
        strings.coverClose = L10n.NativeHome.Cover.close
        strings.mode = L10n.NativeHome.MoreInfo.mode
        strings.fanMode = L10n.NativeHome.MoreInfo.fanMode
        strings.preset = L10n.NativeHome.MoreInfo.preset
        strings.humidifierState = L10n.NativeHome.MoreInfo.Humidifier.state
        strings.source = L10n.NativeHome.MoreInfo.source
        strings.effect = L10n.NativeHome.MoreInfo.effect
        strings.currentTemperature = L10n.NativeHome.MoreInfo.currentTemperature
        strings.currentHumidity = L10n.NativeHome.MoreInfo.currentHumidity
        strings.vacuumStart = L10n.NativeHome.MoreInfo.Vacuum.start
        strings.vacuumPause = L10n.NativeHome.MoreInfo.Vacuum.pause
        strings.vacuumStop = L10n.NativeHome.MoreInfo.Vacuum.stop
        strings.vacuumLocate = L10n.NativeHome.MoreInfo.Vacuum.locate
        strings.vacuumCleanSpot = L10n.NativeHome.MoreInfo.Vacuum.cleanSpot
        strings.automationLastTriggered = L10n.NativeHome.MoreInfo.Automation.lastTriggered
        strings.automationTrigger = L10n.NativeHome.MoreInfo.Automation.trigger
        strings.counterIncrement = L10n.NativeHome.MoreInfo.Counter.increment
        strings.counterDecrement = L10n.NativeHome.MoreInfo.Counter.decrement
        strings.counterReset = L10n.NativeHome.MoreInfo.Counter.reset
        strings.sunRising = L10n.NativeHome.MoreInfo.Sun.rising
        strings.sunSetting = L10n.NativeHome.MoreInfo.Sun.setting
        strings.sunElevation = L10n.NativeHome.MoreInfo.Sun.elevation
        strings.sunAzimuth = L10n.NativeHome.MoreInfo.Sun.azimuth
        strings.remoteActivity = L10n.NativeHome.MoreInfo.Remote.activity
        strings.scriptIdle = L10n.NativeHome.MoreInfo.Script.idle
        strings.scriptRunningSingle = L10n.NativeHome.MoreInfo.Script.runningSingle
        strings.scriptRunningParallel = { L10n.NativeHome.MoreInfo.Script.runningParallel($0) }
        strings.scriptRunningQueued = { L10n.NativeHome.MoreInfo.Script.runningQueued($0) }
        strings.scriptCancel = L10n.NativeHome.MoreInfo.Script.cancel
        strings.scriptCancelAll = L10n.NativeHome.MoreInfo.Script.cancelAll
        strings.scriptRun = L10n.NativeHome.MoreInfo.Script.run
        strings.scriptRunScript = L10n.NativeHome.MoreInfo.Script.runScript
        strings.form = .app
        strings.toggleEntity = { L10n.NativeHome.MoreInfo.Toggle.toggle($0) }
        strings.turnEntityOn = { L10n.NativeHome.MoreInfo.Toggle.turnOn($0) }
        strings.turnEntityOff = { L10n.NativeHome.MoreInfo.Toggle.turnOff($0) }
        strings.vacuumCleanAreas = L10n.NativeHome.MoreInfo.Vacuum.cleanAreas
        strings.vacuumStartCleaningAreas = L10n.NativeHome.MoreInfo.Vacuum.startCleaningAreas
        strings.vacuumNoAreasHeader = L10n.NativeHome.MoreInfo.Vacuum.noAreasHeader
        strings.vacuumNoAreasText = L10n.NativeHome.MoreInfo.Vacuum.noAreasText
        strings.vacuumNoAreasTextNonAdmin = L10n.NativeHome.MoreInfo.Vacuum.noAreasTextNonAdmin
        strings.vacuumConfigure = L10n.NativeHome.MoreInfo.Vacuum.configure
        strings.vacuumConfigureAreaMapping = L10n.NativeHome.MoreInfo.Vacuum.configureAreaMapping
        strings.vacuumCleanAreasOrderHint = L10n.NativeHome.MoreInfo.Vacuum.cleanAreasOrderHint
        strings.vacuumOtherAreas = L10n.NativeHome.MoreInfo.Vacuum.otherAreas
        strings.vacuumReturnHome = L10n.NativeHome.MoreInfo.Vacuum.returnHome
        strings.vacuumStartPause = L10n.NativeHome.MoreInfo.Vacuum.startPause
        strings.mediaSoundMode = L10n.NativeHome.Media.soundMode
        strings.weatherAirPressure = L10n.NativeHome.Weather.airPressure
        strings.weatherHumidity = L10n.NativeHome.Weather.humidity
        strings.weatherWindSpeed = L10n.NativeHome.Weather.windSpeed
        strings.weatherVisibility = L10n.NativeHome.Weather.visibility
        strings.weatherForecast = L10n.NativeHome.Weather.forecast
        strings.weatherDaily = L10n.NativeHome.Weather.daily
        strings.weatherTwiceDaily = L10n.NativeHome.Weather.twiceDaily
        strings.weatherHourly = L10n.NativeHome.Weather.hourly
        strings.weatherDay = L10n.NativeHome.Weather.day
        strings.weatherNight = L10n.NativeHome.Weather.night
        strings.weatherCardinalDirection = { DashboardWindDirectionText.text(for: $0) }
        strings.lawnMowerStart = L10n.NativeHome.MoreInfo.LawnMower.start
        strings.lawnMowerPause = L10n.NativeHome.MoreInfo.LawnMower.pause
        strings.lawnMowerStop = L10n.NativeHome.MoreInfo.LawnMower.stop
        strings.lawnMowerDock = L10n.NativeHome.MoreInfo.LawnMower.dock
        strings.coverOpenLabel = L10n.NativeHome.MoreInfo.Cover.openLabel
        strings.coverStopLabel = L10n.NativeHome.MoreInfo.Cover.stopLabel
        strings.coverCloseLabel = L10n.NativeHome.MoreInfo.Cover.closeLabel
        strings.coverOpenTiltLabel = L10n.NativeHome.MoreInfo.Cover.openTiltLabel
        strings.coverCloseTiltLabel = L10n.NativeHome.MoreInfo.Cover.closeTiltLabel
        strings.coverPosition = L10n.NativeHome.MoreInfo.Cover.position
        strings.coverTiltPosition = L10n.NativeHome.MoreInfo.Cover.tiltPosition
        strings.coverRequested = { L10n.NativeHome.MoreInfo.Cover.requested($0) }
        strings.coverRequestedOpen = L10n.NativeHome.MoreInfo.Cover.requestedOpen
        strings.coverRequestedClosed = L10n.NativeHome.MoreInfo.Cover.requestedClosed
        strings.coverCurrently = { L10n.NativeHome.MoreInfo.Cover.currently($0) }
        strings.coverCurrentlyUnknown = L10n.NativeHome.MoreInfo.Cover.currentlyUnknown
        strings.coverOpensOnRelease = L10n.NativeHome.MoreInfo.Cover.opensOnRelease
        strings.coverClosesOnRelease = L10n.NativeHome.MoreInfo.Cover.closesOnRelease
        strings.coverSetPosition = { L10n.NativeHome.MoreInfo.Cover.setPosition($0) }
        strings.coverSetTiltPosition = { L10n.NativeHome.MoreInfo.Cover.setTiltPosition($0) }
        strings.updateInstalledVersion = L10n.NativeHome.MoreInfo.Update.installedVersion
        strings.updateLatestVersion = L10n.NativeHome.MoreInfo.Update.latestVersion
        strings.updateBackup = L10n.NativeHome.MoreInfo.Update.backup
        // Covers, valves and actions: the features under a tile.
        strings.valveOpenLabel = L10n.NativeHome.Feature.Valve.openLabel
        strings.valveCloseLabel = L10n.NativeHome.Feature.Valve.closeLabel
        strings.valveStopLabel = L10n.NativeHome.Feature.Valve.stopLabel
        strings.coverFavoritePositions = L10n.NativeHome.Feature.coverFavoritePositions
        strings.coverFavoriteTiltPositions = L10n.NativeHome.Feature.coverFavoriteTiltPositions
        strings.valveFavoritePositions = L10n.NativeHome.Feature.valveFavoritePositions
        strings.updateSkip = L10n.NativeHome.Feature.Update.skip
        strings.updateInstall = L10n.NativeHome.Feature.Update.install
        strings.updateBackupTitle = L10n.NativeHome.Feature.Update.backupTitle
        strings.updateBackupText = L10n.NativeHome.Feature.Update.backupText
        strings.updateBackupCreate = L10n.NativeHome.Feature.Update.backupCreate
        strings.updateBackupNo = L10n.NativeHome.Feature.Update.backupNo
        strings.dateSetSetDate = L10n.NativeHome.Feature.DateSet.setDate
        strings.dateSetPickerTitle = L10n.NativeHome.Feature.DateSet.pickerTitle
        strings.dateSetToday = L10n.NativeHome.Feature.DateSet.today
        strings.mediaTurnOn = L10n.NativeHome.Media.turnOn
        strings.mediaTurnOff = L10n.NativeHome.Media.turnOff
        strings.mediaPlay = L10n.NativeHome.Media.play
        strings.mediaPause = L10n.NativeHome.Media.pause
        strings.mediaStop = L10n.NativeHome.Media.stop
        strings.mediaNextTrack = L10n.NativeHome.Media.nextTrack
        strings.mediaPreviousTrack = L10n.NativeHome.Media.previousTrack
        strings.mediaShuffle = L10n.NativeHome.Media.shuffle
        strings.mediaRepeat = L10n.NativeHome.Media.repeat
        strings.mediaVolumeDown = L10n.NativeHome.Media.volumeDown
        strings.mediaVolumeUp = L10n.NativeHome.Media.volumeUp
        strings.mediaVolumeMute = L10n.NativeHome.Media.volumeMute
        strings.mediaBrowse = L10n.NativeHome.Media.browse
        strings.mediaJoin = L10n.NativeHome.Media.join
        strings.alarmModeHome = L10n.NativeHome.MoreInfo.Alarm.Mode.home
        strings.alarmModeAway = L10n.NativeHome.MoreInfo.Alarm.Mode.away
        strings.alarmModeNight = L10n.NativeHome.MoreInfo.Alarm.Mode.night
        strings.alarmModeVacation = L10n.NativeHome.MoreInfo.Alarm.Mode.vacation
        strings.alarmModeCustomBypass = L10n.NativeHome.MoreInfo.Alarm.Mode.custom
        strings.alarmModeDisarmed = L10n.NativeHome.MoreInfo.Alarm.Mode.disarmed
        strings.fanSpeedLow = L10n.NativeHome.MoreInfo.Fan.Speed.low
        strings.fanSpeedMedium = L10n.NativeHome.MoreInfo.Fan.Speed.medium
        strings.fanSpeedHigh = L10n.NativeHome.MoreInfo.Fan.Speed.high
        strings.waterHeaterTarget = L10n.NativeHome.MoreInfo.WaterHeater.target
        strings.history = L10n.NativeHome.MoreInfo.history
        strings.activity = L10n.NativeHome.MoreInfo.activity
        strings.showMore = L10n.NativeHome.MoreInfo.showMore
        strings.historyAggregate = L10n.NativeHome.MoreInfo.historyAggregate
        strings.lightFavoriteColor = { L10n.NativeHome.MoreInfo.Light.favoriteColor($0) }
        strings.alarmEnterCode = L10n.NativeHome.MoreInfo.Alarm.enterCode
        strings.alarmCode = L10n.NativeHome.MoreInfo.Alarm.code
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
        strings.repairsTitle = L10n.NativeHome.Repairs.title
        strings.repairsCount = { count in
            switch count {
            case 0: return L10n.NativeHome.Repairs.none
            case 1: return L10n.NativeHome.Repairs.Count.one(count)
            default: return L10n.NativeHome.Repairs.Count.other(count)
            }
        }
        strings.updatesTitle = L10n.NativeHome.Updates.title
        strings.updatesCount = { count in
            switch count {
            case 0: return L10n.NativeHome.Updates.none
            case 1: return L10n.NativeHome.Updates.Count.one(count)
            default: return L10n.NativeHome.Updates.Count.other(count)
            }
        }
        strings.discoveredDevicesTitle = L10n.NativeHome.DiscoveredDevices.title
        strings.discoveredDevicesCount = { count in
            switch count {
            case 0: return L10n.NativeHome.DiscoveredDevices.none
            case 1: return L10n.NativeHome.DiscoveredDevices.Count.one(count)
            default: return L10n.NativeHome.DiscoveredDevices.Count.other(count)
            }
        }
        strings.summaryText = { DashboardHomeSummaryText.text(for: $0) }
        strings.home = .app
        strings.applyFeatureStrings()
        return strings
    }

    /// The words of the features under a tile.
    private mutating func applyFeatureStrings() {
        mediaVolume = L10n.NativeHome.Feature.Media.volume
        mediaVolumeMuteOn = L10n.NativeHome.Feature.Media.volumeMute
        mediaVolumeMuteOff = L10n.NativeHome.Feature.Media.volumeUnmute
        lightHue = L10n.NativeHome.Feature.Light.hue
        lightSaturation = L10n.NativeHome.Feature.Light.saturation
        lightColorTemperature = L10n.NativeHome.Feature.Light.colorTemperature
        fanOscillate = L10n.NativeHome.Feature.Fan.oscillate
        yes = L10n.yesLabel
        no = L10n.noLabel
        timerStart = L10n.Component.Timer.start
        timerRestart = L10n.NativeHome.Feature.Timer.restart
        timerPause = L10n.Component.Timer.pause
        timerCancel = L10n.Component.Timer.cancel
        timerFinish = L10n.Component.Timer.finish
        timerPresets = L10n.NativeHome.Feature.Timer.presets
        timerStartPreset = { L10n.NativeHome.Feature.Timer.startPreset($0) }
        forecastEmpty = L10n.NativeHome.Feature.Forecast.empty
        areaControl = { control, isOn in
            typealias Controls = L10n.NativeHome.Feature.AreaControls
            return switch control {
            case .light: isOn ? Controls.Light.on : Controls.Light.off
            case .fan: isOn ? Controls.Fan.on : Controls.Fan.off
            case .switch: isOn ? Controls.Switch.on : Controls.Switch.off
            case .coverAwning: isOn ? Controls.CoverAwning.on : Controls.CoverAwning.off
            case .coverBlind: isOn ? Controls.CoverBlind.on : Controls.CoverBlind.off
            case .coverCurtain: isOn ? Controls.CoverCurtain.on : Controls.CoverCurtain.off
            case .coverDamper: isOn ? Controls.CoverDamper.on : Controls.CoverDamper.off
            case .coverDoor: isOn ? Controls.CoverDoor.on : Controls.CoverDoor.off
            case .coverGarage: isOn ? Controls.CoverGarage.on : Controls.CoverGarage.off
            case .coverGate: isOn ? Controls.CoverGate.on : Controls.CoverGate.off
            case .coverShade: isOn ? Controls.CoverShade.on : Controls.CoverShade.off
            case .coverShutter: isOn ? Controls.CoverShutter.on : Controls.CoverShutter.off
            case .coverWindow: isOn ? Controls.CoverWindow.on : Controls.CoverWindow.off
            }
        }
    }
}
