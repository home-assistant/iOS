import HADashboardPanelsKit
import Shared

extension DashboardConfigStrings {
    /// The words of the settings pages about the home's registries in the user's language, from
    /// the app's translations.
    static var app: DashboardConfigStrings {
        typealias Config = L10n.NativeHome.Config
        var strings = DashboardConfigStrings()
        strings.loadFailed = Config.loadFailed
        strings.search = Config.search
        strings.noResults = Config.noResults
        strings.areasTitle = Config.areasTitle
        strings.areasOtherAreas = Config.areasOtherAreas
        strings.areasNoAreas = Config.areasNoAreas
        strings.areaNotFound = Config.areaNotFound
        strings.areaEntities = Config.areaEntities
        strings.areaNoEntities = Config.areaNoEntities
        strings.areaAssigned = Config.areaAssigned
        strings.areaTargeting = Config.areaTargeting
        strings.devicesTitle = Config.devicesTitle
        strings.devicesNone = Config.devicesNone
        strings.unnamedDevice = Config.unnamedDevice
        strings.automationsHeading = Config.automationsHeading
        strings.automationsNone = Config.automationsNone
        strings.scenesHeading = Config.scenesHeading
        strings.scenesNone = Config.scenesNone
        strings.scriptsHeading = Config.scriptsHeading
        strings.scriptsNone = Config.scriptsNone
        strings.filters = Config.filters
        strings.status = Config.status
        strings.dontGroup = Config.dontGroup
        strings.ungrouped = Config.ungrouped
        strings.columnArea = Config.columnArea
        strings.columnAvailability = Config.columnAvailability
        strings.columnIntegration = Config.columnIntegration
        strings.columnManufacturer = Config.columnManufacturer
        strings.columnDevice = Config.columnDevice
        strings.columnDomain = Config.columnDomain
        strings.columnVisibility = Config.columnVisibility
        strings.statusDisabled = Config.statusDisabled
        strings.statusEnabled = Config.statusEnabled
        strings.statusHidden = Config.statusHidden
        strings.statusUnavailable = Config.statusUnavailable
        strings.statusReadOnly = Config.statusReadOnly
        strings.statusNotProvided = Config.statusNotProvided
        strings.deviceNotFound = Config.deviceNotFound
        strings.deviceInfoHeading = Config.deviceInfoHeading
        strings.serviceInfoHeading = Config.serviceInfoHeading
        strings.devicePartOfLabel = Config.devicePartOfLabel
        strings.deviceConnectedVia = Config.deviceConnectedVia
        strings.deviceVisit = Config.deviceVisit
        strings.deviceConnectedDevices = Config.deviceConnectedDevices
        strings.deviceChildDevices = Config.deviceChildDevices
        strings.entitiesControl = Config.entitiesControl
        strings.entitiesSensor = Config.entitiesSensor
        strings.entitiesNotify = Config.entitiesNotify
        strings.entitiesEvent = Config.entitiesEvent
        strings.entitiesAssist = Config.entitiesAssist
        strings.entitiesConfig = Config.entitiesConfig
        strings.entitiesDiagnostic = Config.entitiesDiagnostic
        strings.entitiesNone = Config.entitiesNone
        strings.entitiesShowLess = Config.entitiesShowLess
        strings.entityHidden = Config.entityHidden
        strings.entitiesTitle = Config.entitiesTitle
        strings.entitiesNoEntities = Config.entitiesNoEntities
        strings.statusAvailable = Config.statusAvailable
        strings.statusVisible = Config.statusVisible
        strings.integrationsTitle = Config.integrationsTitle
        strings.integrationsSearch = Config.integrationsSearch
        strings.integrationsNone = Config.integrationsNone
        strings.integrationsNoneFound = Config.integrationsNoneFound
        strings.integrationsConfigured = Config.integrationsConfigured
        strings.integrationsDiscovered = Config.integrationsDiscovered
        strings.integrationsIgnored = Config.integrationsIgnored
        strings.integrationsDisabled = Config.integrationsDisabled
        strings.integrationsShowIgnored = Config.integrationsShowIgnored
        strings.integrationsShowDisabled = Config.integrationsShowDisabled
        strings.integrationsNoDevicesOrEntities = Config.integrationsNoDevicesOrEntities
        strings.integrationEntries = Config.integrationEntries
        strings.integrationNoEntries = Config.integrationNoEntries
        strings.automationsTitle = Config.automationsTitle
        strings.scenesTitle = Config.scenesTitle
        strings.scriptsTitle = Config.scriptsTitle
        strings.lastTriggered = Config.lastTriggered
        strings.lastActivated = Config.lastActivated
        strings.never = Config.never
        strings.runActions = Config.runActions
        strings.runScript = Config.runScript
        strings.activateScene = Config.activateScene
        strings.automationEnabled = Config.automationEnabled
        strings.automationDisabled = Config.automationDisabled
        strings.automationUnavailable = Config.automationUnavailable
        strings.automationDescription = Config.automationDescription
        strings.automationMode = Config.automationMode
        strings.category = Config.category
        strings.labelsTitle = Config.labelsTitle
        strings.sceneEntities = Config.sceneEntities
        strings.helpersTitle = Config.helpersTitle
        strings.helpersNone = Config.helpersNone
        strings.labelsNone = Config.labelsNone
        strings.categoriesTitle = Config.categoriesTitle
        strings.categoriesNone = Config.categoriesNone
        strings.tagsTitle = Config.tagsTitle
        strings.tagsNone = Config.tagsNone
        strings.tagsNeverScanned = Config.tagsNeverScanned
        strings.peopleTitle = Config.peopleTitle
        strings.peopleNone = Config.peopleNone
        strings.peopleConfiguredInYAML = Config.peopleConfiguredInYaml
        strings.zonesTitle = Config.zonesTitle
        strings.zonesNone = Config.zonesNone
        strings.zonesConfiguredInYAML = Config.zonesConfiguredInYaml
        strings.zonesHome = Config.zonesHome
        strings.usersTitle = Config.usersTitle
        strings.usersOwner = Config.usersOwner
        strings.usersSystem = Config.usersSystem
        strings.usersLocal = Config.usersLocal
        strings.usersNotActive = Config.usersNotActive
        strings.integrationYAMLEntry = Config.integrationYamlEntry
        strings.countDevices = { plural($0, Config.CountDevices.one, Config.CountDevices.other) }
        strings.countServices = { plural($0, Config.CountServices.one, Config.CountServices.other) }
        strings.countEntities = { plural($0, Config.CountEntities.one, Config.CountEntities.other) }
        strings.devicesSearch = { plural($0, Config.DevicesSearch.one, Config.DevicesSearch.other) }
        strings.entitiesDisabled = { plural($0, Config.EntitiesDisabled.one, Config.EntitiesDisabled.other) }
        strings.entitiesSearch = { plural($0, Config.EntitiesSearch.one, Config.EntitiesSearch.other) }
        strings.countEntries = { plural($0, Config.CountEntries.one, Config.CountEntries.other) }
        strings.automationsSearch = { plural($0, Config.AutomationsSearch.one, Config.AutomationsSearch.other) }
        strings.scenesSearch = { plural($0, Config.ScenesSearch.one, Config.ScenesSearch.other) }
        strings.scriptsSearch = { plural($0, Config.ScriptsSearch.one, Config.ScriptsSearch.other) }
        strings.helpersSearch = { plural($0, Config.HelpersSearch.one, Config.HelpersSearch.other) }
        strings.groupBy = { Config.groupBy($0) }
        strings.sortBy = { Config.sortBy($0) }
        strings.devicePartOf = { Config.devicePartOf($0) }
        strings.deviceManufacturer = { Config.deviceManufacturer($0) }
        strings.deviceFirmware = { Config.deviceFirmware($0) }
        strings.deviceVersion = { Config.deviceVersion($0) }
        strings.deviceHardware = { Config.deviceHardware($0) }
        strings.deviceSerialNumber = { Config.deviceSerialNumber($0) }
        strings.tagsLastScanned = { Config.tagsLastScanned($0) }
        strings.entryState = { state in
            switch state {
            case .loaded: Config.EntryState.loaded
            case .setupError: Config.EntryState.setupError
            case .migrationError: Config.EntryState.migrationError
            case .setupRetry: Config.EntryState.setupRetry
            case .notLoaded: Config.EntryState.notLoaded
            case .failedUnload: Config.EntryState.failedUnload
            case .setupInProgress: Config.EntryState.setupInProgress
            case .unloadInProgress: Config.EntryState.unloadInProgress
            case .unknown: Config.EntryState.unknown
            }
        }
        strings.helperType = { domain in
            switch domain {
            case .inputText: Config.HelperType.inputText
            case .inputNumber: Config.HelperType.inputNumber
            case .inputSelect: Config.HelperType.inputSelect
            case .inputBoolean: Config.HelperType.inputBoolean
            case .inputButton: Config.HelperType.inputButton
            case .inputDatetime: Config.HelperType.inputDatetime
            case .counter: Config.HelperType.counter
            case .timer: Config.HelperType.timer
            case .schedule: Config.HelperType.schedule
            }
        }
        strings.userGroup = { group in
            switch group {
            case .admin: Config.UserGroup.admin
            case .users: Config.UserGroup.users
            case .readOnly: Config.UserGroup.readOnly
            case .unknown: Config.UserGroup.unknown
            }
        }
        strings.deviceDisabledBy = { isService, cause in
            let by = switch cause {
            case .user: Config.DeviceDisabledBy.Cause.user
            case .integration: Config.DeviceDisabledBy.Cause.integration
            case .configEntry: Config.DeviceDisabledBy.Cause.configEntry
            case .device: Config.DeviceDisabledBy.Cause.device
            case .hass, .unknown: Config.DeviceDisabledBy.Cause.hass
            }
            return isService ? Config.DeviceDisabledBy.service(by) : L10n.NativeHome.Config
                .DeviceDisabledBy.device(by)
        }
        strings.entriesAttention = attention(_:count:state:)
        strings.automationsEmptyTitle = Config.automationsEmptyTitle
        strings.automationsEmptyText = Config.automationsEmptyText
        strings.automationsEmptyExample = { Config.automationsEmptyExample($0) }
        strings.scenesEmptyTitle = Config.scenesEmptyTitle
        strings.scenesEmptyText = Config.scenesEmptyText
        strings.scriptsEmptyTitle = Config.scriptsEmptyTitle
        strings.scriptsEmptyText = Config.scriptsEmptyText
        strings.learnMore = Config.learnMore
        return strings
    }

    /// `config_entry.attention.all` and `.some`: "2 entries failed to set up", "1 of 2 entries
    /// need attention".
    private static func attention(_ attention: Int, count: Int, state: ConfigEntryState?) -> String {
        typealias All = L10n.NativeHome.Config.EntriesAttention.All
        typealias Some = L10n.NativeHome.Config.EntriesAttention.Some
        let isAll = attention >= count
        switch state {
        case .setupError:
            return isAll ? plural(count, All.SetupError.one, All.SetupError.other) : Some.setupError(attention, count)
        case .setupRetry:
            return isAll ? plural(count, All.SetupRetry.one, All.SetupRetry.other) : Some.setupRetry(attention, count)
        case .migrationError:
            return isAll
                ? plural(count, All.MigrationError.one, All.MigrationError.other)
                : Some.migrationError(attention, count)
        case .failedUnload:
            return isAll
                ? plural(count, All.FailedUnload.one, All.FailedUnload.other)
                : Some.failedUnload(attention, count)
        case .notLoaded:
            if isAll {
                return plural(count, All.NotLoaded.one, All.NotLoaded.other)
            }
            return attention == 1 ? Some.NotLoaded.one(attention, count) : Some.NotLoaded.other(attention, count)
        default:
            if isAll {
                return plural(count, All.Other.one, All.Other.other)
            }
            return attention == 1 ? Some.Other.one(attention, count) : Some.Other.other(attention, count)
        }
    }

    private static func plural(_ count: Int, _ one: (Int) -> String, _ other: (Int) -> String) -> String {
        count == 1 ? one(count) : other(count)
    }
}
