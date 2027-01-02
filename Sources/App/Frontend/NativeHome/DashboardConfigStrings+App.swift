import HADashboardPanelsKit
import Shared

extension DashboardConfigStrings {
    /// The words of the settings pages about the home's registries in the user's language, from
    /// the app's translations.
    static var app: DashboardConfigStrings {
        typealias Config = L10n.NativeHome.Config
        var strings = DashboardConfigStrings()
        strings.loadFailed = Config.loadFailed
        strings.search = FrontendStrings.uiPanelLovelaceEditorCardGenericSearch
        strings.noResults = Config.noResults
        strings.areasTitle = FrontendStrings.uiComponentsTargetPickerTypeAreas
        strings.areasOtherAreas = FrontendStrings.uiPanelConfigAreasPickerOtherAreas
        strings.areasNoAreas = FrontendStrings.uiPanelConfigAreasPickerNoAreas
        strings.areaNotFound = FrontendStrings.uiCardAreaAreaNotFound
        strings.areaEntities = FrontendStrings.uiPanelConfigDevicesEntitiesEntities
        strings.areaNoEntities = FrontendStrings.uiPanelConfigAreasEditorNoLinkedEntities
        strings.areaAssigned = FrontendStrings.uiPanelConfigAreasAssignedToArea
        strings.areaTargeting = FrontendStrings.uiPanelConfigAreasTargetingArea
        strings.devicesTitle = FrontendStrings.uiPanelConfigDevicesCaption
        strings.devicesNone = FrontendStrings.uiPanelConfigDevicesNoDevices
        strings.unnamedDevice = FrontendStrings.uiPanelLovelaceStrategyHomeUnnamedDevice
        strings.automationsHeading = FrontendStrings.uiPanelConfigDevicesAutomationAutomationsHeading
        strings.automationsNone = FrontendStrings.uiPanelConfigDevicesAutomationNoAutomations
        strings.scenesHeading = FrontendStrings.uiPanelConfigDevicesSceneScenesHeading
        strings.scenesNone = FrontendStrings.uiPanelConfigDevicesSceneNoScenes
        strings.scriptsHeading = FrontendStrings.uiPanelConfigDevicesScriptScriptsHeading
        strings.scriptsNone = FrontendStrings.uiPanelConfigDevicesScriptNoScripts
        strings.filters = FrontendStrings.uiComponentsSubpageDataTableFilters
        strings.status = FrontendStrings.uiPanelConfigEntitiesPickerHeadersStatus
        strings.dontGroup = FrontendStrings.uiComponentsSubpageDataTableDontGroupBy
        strings.ungrouped = FrontendStrings.uiComponentsDataTableUngrouped
        strings.columnArea = FrontendStrings.uiComponentsRelatedItemsArea
        strings.columnAvailability = FrontendStrings.uiPanelConfigEntitiesPickerHeadersAvailability
        strings.columnIntegration = FrontendStrings.uiPanelConfigDevicesDataTableIntegration
        strings.columnManufacturer = FrontendStrings.uiPanelConfigDevicesDataTableManufacturer
        strings.columnDevice = FrontendStrings.uiPanelConfigDevicesDataTableDevice
        strings.columnDomain = FrontendStrings.uiPanelConfigEntitiesPickerHeadersDomain
        strings.columnVisibility = FrontendStrings.uiPanelConfigEntitiesPickerHeadersVisibility
        strings.statusDisabled = FrontendStrings.uiPanelConfigIntegrationsConfigEntryHealthDisabled
        strings.statusEnabled = FrontendStrings.uiPanelConfigEntitiesPickerStatusEnabled
        strings.statusHidden = FrontendStrings.uiPanelConfigEntitiesPickerStatusHidden
        strings.statusUnavailable = FrontendStrings.uiPanelConfigEntitiesPickerStatusUnavailable
        strings.statusReadOnly = FrontendStrings.uiPanelConfigEntitiesPickerStatusUnmanageable
        strings.statusNotProvided = FrontendStrings.uiPanelConfigEntitiesPickerStatusNotProvided
        strings.deviceNotFound = FrontendStrings.uiPanelConfigDevicesDeviceNotFound
        strings.deviceInfoHeading = FrontendStrings.uiPanelConfigDevicesDeviceInfoHeading
        strings.serviceInfoHeading = FrontendStrings.uiPanelConfigDevicesServiceInfoHeading
        strings.devicePartOfLabel = FrontendStrings.uiPanelConfigIntegrationsConfigEntryPartOf
        strings.deviceConnectedVia = FrontendStrings.uiPanelConfigIntegrationsConfigEntryVia
        strings.deviceVisit = FrontendStrings.uiPanelConfigDevicesOpenConfigurationUrl
        strings.deviceConnectedDevices = FrontendStrings.uiPanelConfigDevicesConnectedDevicesHeading
        strings.deviceChildDevices = FrontendStrings.uiPanelConfigDevicesChildDevicesHeading
        strings.entitiesControl = FrontendStrings.uiPanelConfigDevicesEntitiesControl
        strings.entitiesSensor = FrontendStrings.uiPanelConfigDevicesEntitiesSensor
        strings.entitiesNotify = FrontendStrings.uiPanelConfigDevicesEntitiesNotify
        strings.entitiesEvent = FrontendStrings.uiPanelConfigDevicesEntitiesEvent
        strings.entitiesAssist = FrontendStrings.uiPanelLovelaceEditorActionEditorActionsAssist
        strings.entitiesConfig = FrontendStrings.uiPanelConfigDevicesEntitiesConfig
        strings.entitiesDiagnostic = FrontendStrings.uiPanelConfigDevicesEntitiesDiagnostic
        strings.entitiesNone = FrontendStrings.uiPanelConfigDevicesEntitiesNone
        strings.entitiesShowLess = FrontendStrings.uiPanelConfigDevicesEntitiesShowLess
        strings.entityHidden = FrontendStrings.uiPanelConfigDevicesEntitiesHidden
        strings.entitiesTitle = FrontendStrings.uiPanelConfigDevicesEntitiesEntities
        strings.entitiesNoEntities = FrontendStrings.uiPanelConfigZhaGroupsNoEntities
        strings.statusAvailable = FrontendStrings.uiPanelConfigEntitiesPickerStatusAvailable
        strings.statusVisible = FrontendStrings.uiPanelConfigEntitiesPickerStatusVisible
        strings.integrationsTitle = FrontendStrings.uiPanelConfigIntegrationsCaption
        strings.integrationsSearch = FrontendStrings.uiPanelConfigIntegrationsSearch
        strings.integrationsNone = FrontendStrings.uiPanelConfigIntegrationsNone
        strings.integrationsNoneFound = FrontendStrings.uiPanelConfigIntegrationsNoneFound
        strings.integrationsConfigured = FrontendStrings.uiPanelConfigIntegrationsConfigured
        strings.integrationsDiscovered = FrontendStrings.uiPanelConfigIntegrationsDiscovered
        strings.integrationsIgnored = FrontendStrings.uiPanelConfigIntegrationsIgnoreIgnored
        strings.integrationsDisabled = FrontendStrings.uiPanelConfigIntegrationsDisabled
        strings.integrationsShowIgnored = FrontendStrings.uiPanelConfigIntegrationsIgnoreShowIgnored
        strings.integrationsShowDisabled = FrontendStrings.uiPanelConfigIntegrationsDisableShowDisabled
        strings.integrationsNoDevicesOrEntities = FrontendStrings
            .uiPanelConfigIntegrationsConfigEntryNoDevicesOrEntities
        strings.integrationEntries = FrontendStrings.uiPanelConfigIntegrationsIntegrationPageEntries
        strings.integrationNoEntries = FrontendStrings.uiPanelConfigIntegrationsIntegrationPageNoEntries
        strings.automationsTitle = FrontendStrings.uiPanelConfigDevicesAutomationAutomationsHeading
        strings.scenesTitle = FrontendStrings.uiPanelConfigDevicesSceneScenesHeading
        strings.scriptsTitle = FrontendStrings.uiPanelConfigDevicesScriptScriptsHeading
        strings.lastTriggered = FrontendStrings.uiPanelLovelaceEditorCardEntitiesSecondaryInfoValuesLastTriggered
        strings.lastActivated = FrontendStrings.uiPanelConfigScenePickerHeadersLastActivated
        strings.never = FrontendStrings.uiPanelConfigBackupScheduleScheduleOptionsNever
        strings.runActions = FrontendStrings.uiPanelConfigAutomationEditorRun
        strings.runScript = FrontendStrings.uiPanelConfigScriptPickerRun
        strings.activateScene = FrontendStrings.uiCardSceneActivate
        strings.automationEnabled = FrontendStrings.uiPanelConfigEntitiesPickerStatusEnabled
        strings.automationDisabled = FrontendStrings.uiPanelConfigAutomationEditorDisabled
        strings.automationUnavailable = FrontendStrings.uiPanelConfigAutomationEditorUnavailable
        strings.automationDescription = FrontendStrings.uiPanelConfigTagDetailDescription
        strings.automationMode = FrontendStrings.uiPanelConfigAutomationEditorModesLabel
        strings.category = FrontendStrings.uiPanelConfigIntegrationsBrowseByCategory
        strings.labelsTitle = FrontendStrings.uiPanelConfigLabelsCaption
        strings.sceneEntities = FrontendStrings.uiPanelConfigDevicesEntitiesEntities
        strings.helpersTitle = FrontendStrings.uiPanelConfigHelpersCaption
        strings.helpersNone = FrontendStrings.uiPanelConfigHelpersPickerNoHelpers
        strings.labelsNone = FrontendStrings.uiPanelConfigLabelsNoLabels
        strings.categoriesTitle = FrontendStrings.uiPanelConfigIntegrationsSearchSectionCategory
        strings.categoriesNone = Config.categoriesNone
        strings.tagsTitle = FrontendStrings.uiPanelConfigDashboardTagsMain
        strings.tagsNone = FrontendStrings.uiPanelConfigTagNoTags
        strings.tagsNeverScanned = FrontendStrings.uiPanelConfigTagNeverScanned
        strings.peopleTitle = FrontendStrings.uiPanelConfigDashboardPeopleMain
        strings.peopleNone = FrontendStrings.uiPanelConfigPersonNoPersonsCreatedYet
        strings.peopleConfiguredInYAML = FrontendStrings.uiPanelConfigPersonNoteAboutPersonsConfiguredInYaml
        strings.zonesTitle = FrontendStrings.uiPanelConfigZoneCaption
        strings.zonesNone = FrontendStrings.uiPanelConfigZoneNoZonesCreatedYet
        strings.zonesConfiguredInYAML = FrontendStrings.uiPanelConfigZoneConfiguredInYaml
        strings.zonesHome = FrontendStrings.uiPanelConfigZoneCoreLocationDialog
        strings.usersTitle = FrontendStrings.uiPanelConfigUsersCaption
        strings.usersOwner = FrontendStrings.uiPanelConfigUsersEditorOwner
        strings.usersSystem = FrontendStrings.uiPanelConfigUsersIsSystem
        strings.usersLocal = FrontendStrings.uiPanelConfigUsersIsLocal
        strings.usersNotActive = FrontendStrings.uiPanelConfigUsersIsNotActive
        strings.integrationYAMLEntry = FrontendStrings.uiPanelConfigIntegrationsIntegrationPageYamlEntry
        strings.countDevices = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigIntegrationsConfigEntryDevices,
            ["count": $0]
        ) }
        strings.countServices = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigIntegrationsConfigEntryServices,
            ["count": $0]
        ) }
        strings.countEntities = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigMatterPanelEntityCount,
            ["count": $0]
        ) }
        strings.devicesSearch = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigDevicesPickerSearch,
            ["number": $0]
        ) }
        strings.entitiesDisabled = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigDevicesEntitiesDisabledEntities,
            ["count": $0]
        ) }
        strings.entitiesSearch = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigEntitiesPickerSearch,
            ["number": $0]
        ) }
        strings.countEntries = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigIntegrationsConfigEntryEntries,
            ["count": $0]
        ) }
        strings.automationsSearch = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigAutomationPickerSearch,
            ["number": $0]
        ) }
        strings
            .scenesSearch = { FrontendStrings.format(FrontendStrings.uiPanelConfigScenePickerSearch, ["number": $0]) }
        strings
            .scriptsSearch = { FrontendStrings.format(FrontendStrings.uiPanelConfigScriptPickerSearch, ["number": $0]) }
        strings.helpersSearch = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigHelpersPickerSearch,
            ["number": $0]
        ) }
        strings.groupBy = { FrontendStrings.format(
            FrontendStrings.uiComponentsSubpageDataTableGroupBy,
            ["groupColumn": $0]
        ) }
        strings
            .sortBy = { FrontendStrings.format(FrontendStrings.uiComponentsSubpageDataTableSortBy, ["sortColumn": $0]) }
        strings.devicePartOf = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigDevicesDataTablePartOfDevice,
            ["name": $0]
        ) }
        strings.deviceManufacturer = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigIntegrationsConfigEntryManuf,
            ["manufacturer": $0]
        ) }
        strings.deviceFirmware = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigIntegrationsConfigEntryFirmware,
            ["version": $0]
        ) }
        strings.deviceVersion = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigIntegrationsConfigEntryVersion,
            ["version": $0]
        ) }
        strings.deviceHardware = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigIntegrationsConfigEntryHardware,
            ["version": $0]
        ) }
        strings.deviceSerialNumber = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigIntegrationsConfigEntrySerialNumber,
            ["serial_number": $0]
        ) }
        strings.tagsLastScanned = { Config.tagsLastScanned($0) }
        strings.entryState = { state in
            switch state {
            case .loaded: FrontendStrings.uiPanelConfigIntegrationsConfigEntryStateLoaded
            case .setupError: FrontendStrings.uiPanelConfigIntegrationsConfigEntryStateSetupError
            case .migrationError: FrontendStrings.uiPanelConfigIntegrationsConfigEntryStateMigrationError
            case .setupRetry: FrontendStrings.uiPanelConfigIntegrationsConfigEntryStateSetupRetry
            case .notLoaded: FrontendStrings.uiPanelConfigIntegrationsConfigEntryStateNotLoaded
            case .failedUnload: FrontendStrings.uiPanelConfigIntegrationsConfigEntryStateFailedUnload
            case .setupInProgress: FrontendStrings.uiPanelConfigIntegrationsConfigEntryStateSetupInProgress
            case .unloadInProgress: FrontendStrings.uiPanelConfigIntegrationsConfigEntryStateUnloadInProgress
            case .unknown: FrontendStrings.uiPanelConfigAppsDashboardCapabilityStateUnknown
            }
        }
        strings.helperType = { domain in
            switch domain {
            case .inputText: FrontendStrings.uiPanelConfigHelpersTypesInputText
            case .inputNumber: FrontendStrings.uiPanelConfigHelpersTypesInputNumber
            case .inputSelect: FrontendStrings.uiPanelConfigHelpersTypesInputSelect
            case .inputBoolean: FrontendStrings.uiPanelConfigHelpersTypesInputBoolean
            case .inputButton: FrontendStrings.uiPanelConfigHelpersTypesInputButton
            case .inputDatetime: FrontendStrings.uiPanelConfigHelpersTypesInputDatetime
            case .counter: FrontendStrings.uiPanelConfigHelpersTypesCounter
            case .timer: FrontendStrings.uiPanelConfigHelpersTypesTimer
            case .schedule: FrontendStrings.uiPanelConfigHelpersTypesSchedule
            }
        }
        strings.userGroup = { group in
            switch group {
            case .admin: FrontendStrings.groupsSystemAdmin
            case .users: FrontendStrings.uiPanelConfigUsersCaption
            case .readOnly: FrontendStrings.groupsSystemReadOnly
            case .unknown: FrontendStrings.stateDefaultUnknown
            }
        }
        strings.deviceDisabledBy = { isService, cause in
            let by = switch cause {
            case .user: FrontendStrings.uiPanelConfigDevicesDisabledByUser
            case .integration: FrontendStrings.uiPanelConfigDevicesDisabledByIntegration
            case .configEntry: FrontendStrings.uiPanelConfigDevicesDisabledByConfigEntry
            case .device: FrontendStrings.uiPanelConfigDevicesDisabledByDevice
            case .hass, .unknown: FrontendStrings.uiPanelConfigAutomationEditorTriggersTypeHomeassistantLabel
            }
            return FrontendStrings.format(FrontendStrings.uiDialogsDeviceRegistryDetailEnabledCause, [
                "type": isService
                    ? FrontendStrings.uiDialogsDeviceRegistryDetailTypeService
                    : FrontendStrings.uiDialogsDeviceRegistryDetailTypeDevice,
                "cause": by,
            ])
        }
        strings.entriesAttention = attention(_:count:state:)
        strings.automationsEmptyTitle = FrontendStrings.uiPanelConfigAutomationPickerEmptyHeader
        strings.automationsEmptyText = FrontendStrings.uiPanelConfigAutomationPickerEmptyText1
        strings.automationsEmptyExample = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigAutomationPickerEmptyText2,
            ["user": $0]
        ) }
        strings.scenesEmptyTitle = FrontendStrings.uiPanelConfigScenePickerEmptyHeader
        strings.scenesEmptyText = FrontendStrings.uiPanelConfigScenePickerEmptyText
        strings.scriptsEmptyTitle = FrontendStrings.uiPanelConfigScriptPickerEmptyHeader
        strings.scriptsEmptyText = FrontendStrings.uiPanelConfigScriptPickerEmptyText
        strings.learnMore = FrontendStrings.uiPanelConfigCommonLearnMore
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
