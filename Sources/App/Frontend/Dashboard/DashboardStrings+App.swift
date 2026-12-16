import Shared

extension DashboardStrings {
    /// The dashboards' own words in the user's language, from the app's translations.
    static var app: DashboardStrings {
        var strings = DashboardStrings()
        strings.ok = L10n.okLabel
        strings.cancel = L10n.cancelLabel
        strings.entityNotFound = L10n.NativeHome.entityNotFound
        strings.areaNotFound = L10n.NativeHome.Area.notFound
        strings.details = L10n.NativeHome.Tile.details
        strings.run = L10n.NativeHome.MoreInfo.run
        strings.press = L10n.NativeHome.MoreInfo.press
        strings.historyAndSettings = L10n.NativeHome.MoreInfo.historyAndSettings
        strings.logbookEmpty = L10n.NativeHome.Logbook.empty
        strings.cardNotAvailable = L10n.NativeHome.UnsupportedCard.title
        strings.cardNotAvailableMessage = { L10n.NativeHome.UnsupportedCard.message($0) }
        strings.rowNotAvailable = L10n.NativeHome.UnsupportedRow.title
        strings.startingMessage = L10n.NativeHome.Starting.message
        strings.recoveryModeHeader = L10n.NativeHome.RecoveryMode.header
        strings.recoveryModeDescription = L10n.NativeHome.RecoveryMode.description
        strings.coverOpen = L10n.NativeHome.Cover.open
        strings.coverStop = L10n.NativeHome.Cover.stop
        strings.coverClose = L10n.NativeHome.Cover.close
        strings.mode = L10n.NativeHome.MoreInfo.mode
        strings.fanMode = L10n.NativeHome.MoreInfo.fanMode
        strings.preset = L10n.NativeHome.MoreInfo.preset
        strings.power = L10n.NativeHome.MoreInfo.power
        strings.source = L10n.NativeHome.MoreInfo.source
        strings.effect = L10n.NativeHome.MoreInfo.effect
        strings.currentTemperature = L10n.NativeHome.MoreInfo.currentTemperature
        strings.currentHumidity = L10n.NativeHome.MoreInfo.currentHumidity
        strings.vacuumStart = L10n.NativeHome.MoreInfo.Vacuum.start
        strings.vacuumPause = L10n.NativeHome.MoreInfo.Vacuum.pause
        strings.vacuumStop = L10n.NativeHome.MoreInfo.Vacuum.stop
        strings.vacuumLocate = L10n.NativeHome.MoreInfo.Vacuum.locate
        strings.vacuumCleanSpot = L10n.NativeHome.MoreInfo.Vacuum.cleanSpot
        strings.vacuumReturnHome = L10n.NativeHome.MoreInfo.Vacuum.returnHome
        strings.updateInstalledVersion = L10n.NativeHome.MoreInfo.Update.installedVersion
        strings.updateLatestVersion = L10n.NativeHome.MoreInfo.Update.latestVersion
        strings.updateBackup = L10n.NativeHome.MoreInfo.Update.backup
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
        return strings
    }
}
