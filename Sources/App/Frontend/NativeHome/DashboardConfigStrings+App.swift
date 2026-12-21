import HADashboardPanelsKit
import Shared

extension DashboardConfigStrings {
    /// The words of the settings pages about the home's registries in the user's language, from
    /// the app's translations.
    static var app: DashboardConfigStrings {
        var strings = DashboardConfigStrings()
        strings.loadFailed = L10n.NativeHome.Config.loadFailed
        strings.search = L10n.NativeHome.Config.search
        strings.noResults = L10n.NativeHome.Config.noResults
        strings.areasTitle = L10n.NativeHome.Config.areasTitle
        strings.areasOtherAreas = L10n.NativeHome.Config.areasOtherAreas
        strings.areasNoAreas = L10n.NativeHome.Config.areasNoAreas
        strings.areaNotFound = L10n.NativeHome.Config.areaNotFound
        strings.areaEntities = L10n.NativeHome.Config.areaEntities
        strings.areaNoEntities = L10n.NativeHome.Config.areaNoEntities
        strings.areaAssigned = L10n.NativeHome.Config.areaAssigned
        strings.areaTargeting = L10n.NativeHome.Config.areaTargeting
        strings.devicesTitle = L10n.NativeHome.Config.devicesTitle
        strings.devicesNone = L10n.NativeHome.Config.devicesNone
        strings.unnamedDevice = L10n.NativeHome.Config.unnamedDevice
        strings.automationsHeading = L10n.NativeHome.Config.automationsHeading
        strings.automationsNone = L10n.NativeHome.Config.automationsNone
        strings.scenesHeading = L10n.NativeHome.Config.scenesHeading
        strings.scenesNone = L10n.NativeHome.Config.scenesNone
        strings.scriptsHeading = L10n.NativeHome.Config.scriptsHeading
        strings.scriptsNone = L10n.NativeHome.Config.scriptsNone
        strings.filters = L10n.NativeHome.Config.filters
        strings.status = L10n.NativeHome.Config.status
        strings.dontGroup = L10n.NativeHome.Config.dontGroup
        strings.ungrouped = L10n.NativeHome.Config.ungrouped
        strings.columnArea = L10n.NativeHome.Config.columnArea
        strings.columnIntegration = L10n.NativeHome.Config.columnIntegration
        strings.columnManufacturer = L10n.NativeHome.Config.columnManufacturer
        strings.columnDevice = L10n.NativeHome.Config.columnDevice
        strings.columnDomain = L10n.NativeHome.Config.columnDomain
        strings.statusDisabled = L10n.NativeHome.Config.statusDisabled
        strings.statusEnabled = L10n.NativeHome.Config.statusEnabled
        strings.statusHidden = L10n.NativeHome.Config.statusHidden
        strings.statusUnavailable = L10n.NativeHome.Config.statusUnavailable
        strings.statusReadOnly = L10n.NativeHome.Config.statusReadOnly
        strings.statusNotProvided = L10n.NativeHome.Config.statusNotProvided
        strings.deviceNotFound = L10n.NativeHome.Config.deviceNotFound
        strings.deviceInfoHeading = L10n.NativeHome.Config.deviceInfoHeading
        strings.serviceInfoHeading = L10n.NativeHome.Config.serviceInfoHeading
        strings.devicePartOfLabel = L10n.NativeHome.Config.devicePartOfLabel
        strings.deviceConnectedVia = L10n.NativeHome.Config.deviceConnectedVia
        strings.deviceVisit = L10n.NativeHome.Config.deviceVisit
        strings.deviceConnectedDevices = L10n.NativeHome.Config.deviceConnectedDevices
        strings.deviceChildDevices = L10n.NativeHome.Config.deviceChildDevices
        strings.entitiesControl = L10n.NativeHome.Config.entitiesControl
        strings.entitiesSensor = L10n.NativeHome.Config.entitiesSensor
        strings.entitiesNotify = L10n.NativeHome.Config.entitiesNotify
        strings.entitiesEvent = L10n.NativeHome.Config.entitiesEvent
        strings.entitiesAssist = L10n.NativeHome.Config.entitiesAssist
        strings.entitiesConfig = L10n.NativeHome.Config.entitiesConfig
        strings.entitiesDiagnostic = L10n.NativeHome.Config.entitiesDiagnostic
        strings.entitiesNone = L10n.NativeHome.Config.entitiesNone
        strings.entitiesShowLess = L10n.NativeHome.Config.entitiesShowLess
        strings.entityHidden = L10n.NativeHome.Config.entityHidden
        strings.entitiesTitle = L10n.NativeHome.Config.entitiesTitle
        strings.entitiesNoEntities = L10n.NativeHome.Config.entitiesNoEntities
        strings.statusAvailable = L10n.NativeHome.Config.statusAvailable
        strings.statusVisible = L10n.NativeHome.Config.statusVisible
        strings.integrationsTitle = L10n.NativeHome.Config.integrationsTitle
        strings.integrationsSearch = L10n.NativeHome.Config.integrationsSearch
        strings.integrationsNone = L10n.NativeHome.Config.integrationsNone
        strings.integrationsNoneFound = L10n.NativeHome.Config.integrationsNoneFound
        strings.integrationsConfigured = L10n.NativeHome.Config.integrationsConfigured
        strings.integrationsDiscovered = L10n.NativeHome.Config.integrationsDiscovered
        strings.integrationsIgnored = L10n.NativeHome.Config.integrationsIgnored
        strings.integrationsDisabled = L10n.NativeHome.Config.integrationsDisabled
        strings.integrationsShowIgnored = L10n.NativeHome.Config.integrationsShowIgnored
        strings.integrationsShowDisabled = L10n.NativeHome.Config.integrationsShowDisabled
        strings.integrationsNoDevicesOrEntities = L10n.NativeHome.Config.integrationsNoDevicesOrEntities
        strings.integrationEntries = L10n.NativeHome.Config.integrationEntries
        strings.integrationNoEntries = L10n.NativeHome.Config.integrationNoEntries
        strings.automationsTitle = L10n.NativeHome.Config.automationsTitle
        strings.scenesTitle = L10n.NativeHome.Config.scenesTitle
        strings.scriptsTitle = L10n.NativeHome.Config.scriptsTitle
        strings.automationsNoneFound = L10n.NativeHome.Config.automationsNoneFound
        strings.scenesNoneFound = L10n.NativeHome.Config.scenesNoneFound
        strings.scriptsNoneFound = L10n.NativeHome.Config.scriptsNoneFound
        strings.lastTriggered = L10n.NativeHome.Config.lastTriggered
        strings.lastActivated = L10n.NativeHome.Config.lastActivated
        strings.never = L10n.NativeHome.Config.never
        strings.runActions = L10n.NativeHome.Config.runActions
        strings.runScript = L10n.NativeHome.Config.runScript
        strings.activateScene = L10n.NativeHome.Config.activateScene
        strings.automationEnabled = L10n.NativeHome.Config.automationEnabled
        strings.automationDisabled = L10n.NativeHome.Config.automationDisabled
        strings.automationUnavailable = L10n.NativeHome.Config.automationUnavailable
        strings.automationDescription = L10n.NativeHome.Config.automationDescription
        strings.automationMode = L10n.NativeHome.Config.automationMode
        strings.category = L10n.NativeHome.Config.category
        strings.labelsTitle = L10n.NativeHome.Config.labelsTitle
        strings.sceneEntities = L10n.NativeHome.Config.sceneEntities
        strings.helpersTitle = L10n.NativeHome.Config.helpersTitle
        strings.helpersNone = L10n.NativeHome.Config.helpersNone
        strings.labelsNone = L10n.NativeHome.Config.labelsNone
        strings.categoriesTitle = L10n.NativeHome.Config.categoriesTitle
        strings.categoriesNone = L10n.NativeHome.Config.categoriesNone
        strings.tagsTitle = L10n.NativeHome.Config.tagsTitle
        strings.tagsNone = L10n.NativeHome.Config.tagsNone
        strings.tagsNeverScanned = L10n.NativeHome.Config.tagsNeverScanned
        strings.peopleTitle = L10n.NativeHome.Config.peopleTitle
        strings.peopleNone = L10n.NativeHome.Config.peopleNone
        strings.peopleConfiguredInYAML = L10n.NativeHome.Config.peopleConfiguredInYaml
        strings.zonesTitle = L10n.NativeHome.Config.zonesTitle
        strings.zonesNone = L10n.NativeHome.Config.zonesNone
        strings.zonesConfiguredInYAML = L10n.NativeHome.Config.zonesConfiguredInYaml
        strings.zonesHome = L10n.NativeHome.Config.zonesHome
        strings.usersTitle = L10n.NativeHome.Config.usersTitle
        strings.usersOwner = L10n.NativeHome.Config.usersOwner
        strings.usersSystem = L10n.NativeHome.Config.usersSystem
        strings.usersLocal = L10n.NativeHome.Config.usersLocal
        strings.usersNotActive = L10n.NativeHome.Config.usersNotActive
        strings.integrationYAMLEntry = L10n.NativeHome.Config.integrationYamlEntry
        strings.countDevices = { count in
            count == 1 ? L10n.NativeHome.Config.CountDevices.one(count) : L10n.NativeHome.Config.CountDevices.other(count)
        }
        strings.countServices = { count in
            count == 1 ? L10n.NativeHome.Config.CountServices.one(count) : L10n.NativeHome.Config.CountServices.other(count)
        }
        strings.countEntities = { count in
            count == 1 ? L10n.NativeHome.Config.CountEntities.one(count) : L10n.NativeHome.Config.CountEntities.other(count)
        }
        strings.devicesSearch = { count in
            count == 1 ? L10n.NativeHome.Config.DevicesSearch.one(count) : L10n.NativeHome.Config.DevicesSearch.other(count)
        }
        strings.entitiesDisabled = { count in
            count == 1 ? L10n.NativeHome.Config.EntitiesDisabled.one(count) : L10n.NativeHome.Config.EntitiesDisabled.other(count)
        }
        strings.entitiesSearch = { count in
            count == 1 ? L10n.NativeHome.Config.EntitiesSearch.one(count) : L10n.NativeHome.Config.EntitiesSearch.other(count)
        }
        strings.countEntries = { count in
            count == 1 ? L10n.NativeHome.Config.CountEntries.one(count) : L10n.NativeHome.Config.CountEntries.other(count)
        }
        strings.automationsSearch = { count in
            count == 1 ? L10n.NativeHome.Config.AutomationsSearch.one(count) : L10n.NativeHome.Config.AutomationsSearch.other(count)
        }
        strings.scenesSearch = { count in
            count == 1 ? L10n.NativeHome.Config.ScenesSearch.one(count) : L10n.NativeHome.Config.ScenesSearch.other(count)
        }
        strings.scriptsSearch = { count in
            count == 1 ? L10n.NativeHome.Config.ScriptsSearch.one(count) : L10n.NativeHome.Config.ScriptsSearch.other(count)
        }
        strings.helpersSearch = { count in
            count == 1 ? L10n.NativeHome.Config.HelpersSearch.one(count) : L10n.NativeHome.Config.HelpersSearch.other(count)
        }
        strings.groupBy = { L10n.NativeHome.Config.groupBy($0) }
        strings.devicePartOf = { L10n.NativeHome.Config.devicePartOf($0) }
        strings.deviceManufacturer = { L10n.NativeHome.Config.deviceManufacturer($0) }
        strings.deviceFirmware = { L10n.NativeHome.Config.deviceFirmware($0) }
        strings.deviceVersion = { L10n.NativeHome.Config.deviceVersion($0) }
        strings.deviceHardware = { L10n.NativeHome.Config.deviceHardware($0) }
        strings.deviceSerialNumber = { L10n.NativeHome.Config.deviceSerialNumber($0) }
        strings.tagsLastScanned = { L10n.NativeHome.Config.tagsLastScanned($0) }
        strings.entryState = { state in
            switch state {
            case .loaded: L10n.NativeHome.Config.EntryState.loaded
            case .setupError: L10n.NativeHome.Config.EntryState.setupError
            case .migrationError: L10n.NativeHome.Config.EntryState.migrationError
            case .setupRetry: L10n.NativeHome.Config.EntryState.setupRetry
            case .notLoaded: L10n.NativeHome.Config.EntryState.notLoaded
            case .failedUnload: L10n.NativeHome.Config.EntryState.failedUnload
            case .setupInProgress: L10n.NativeHome.Config.EntryState.setupInProgress
            case .unloadInProgress: L10n.NativeHome.Config.EntryState.unloadInProgress
            case .unknown: L10n.NativeHome.Config.EntryState.unknown
            }
        }
        strings.helperType = { domain in
            switch domain {
            case .inputText: L10n.NativeHome.Config.HelperType.inputText
            case .inputNumber: L10n.NativeHome.Config.HelperType.inputNumber
            case .inputSelect: L10n.NativeHome.Config.HelperType.inputSelect
            case .inputBoolean: L10n.NativeHome.Config.HelperType.inputBoolean
            case .inputButton: L10n.NativeHome.Config.HelperType.inputButton
            case .inputDatetime: L10n.NativeHome.Config.HelperType.inputDatetime
            case .counter: L10n.NativeHome.Config.HelperType.counter
            case .timer: L10n.NativeHome.Config.HelperType.timer
            case .schedule: L10n.NativeHome.Config.HelperType.schedule
            }
        }
        strings.userGroup = { group in
            switch group {
            case .admin: L10n.NativeHome.Config.UserGroup.admin
            case .users: L10n.NativeHome.Config.UserGroup.users
            case .readOnly: L10n.NativeHome.Config.UserGroup.readOnly
            case .unknown: L10n.NativeHome.Config.UserGroup.unknown
            }
        }
        strings.deviceDisabledBy = { isService, cause in
            let by = switch cause {
            case .user: L10n.NativeHome.Config.DeviceDisabledBy.Cause.user
            case .integration: L10n.NativeHome.Config.DeviceDisabledBy.Cause.integration
            case .configEntry: L10n.NativeHome.Config.DeviceDisabledBy.Cause.configEntry
            case .device: L10n.NativeHome.Config.DeviceDisabledBy.Cause.device
            case .hass, .unknown: L10n.NativeHome.Config.DeviceDisabledBy.Cause.hass
            }
            return isService ? L10n.NativeHome.Config.DeviceDisabledBy.service(by) : L10n.NativeHome.Config.DeviceDisabledBy.device(by)
        }
        strings.entriesAttention = attention(_:count:state:)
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
