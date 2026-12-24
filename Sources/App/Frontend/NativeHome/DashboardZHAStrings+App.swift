import HADashboardPanelsKit
import Shared

private typealias Words = L10n.NativeHome.Integrations.Zha

extension DashboardZHAStrings {
    /// The Zigbee panel's words in the user's language, from the app's translations.
    static var app: DashboardZHAStrings {
        var strings = DashboardZHAStrings()
        strings.commonClusters = Words.commonClusters
        strings.commonManufacturerCodeOverride = Words.commonManufacturerCodeOverride
        strings.commonValue = Words.commonValue
        strings.configurationPageStatusTitle = Words.configurationPageStatusTitle
        strings.configurationPageStatusOnline = Words.configurationPageStatusOnline
        strings.configurationPageStatusOffline = Words.configurationPageStatusOffline
        strings.configurationPageDevices = { a0 in
            a0 == 1
                ? Words.ConfigurationPageDevices.one(a0)
                : Words.ConfigurationPageDevices.other(a0)
        }
        strings.configurationPageDevicesOffline = { Words.configurationPageDevicesOffline($0) }
        strings.configurationPageDeviceCount = { a0 in
            a0 == 1
                ? Words.ConfigurationPageDeviceCount.one(a0)
                : Words.ConfigurationPageDeviceCount.other(a0)
        }
        strings.configurationPageEntityCount = { a0 in
            a0 == 1
                ? Words.ConfigurationPageEntityCount.one(a0)
                : Words.ConfigurationPageEntityCount.other(a0)
        }
        strings.configurationPageGroupCount = { a0 in
            a0 == 1
                ? Words.ConfigurationPageGroupCount.one(a0)
                : Words.ConfigurationPageGroupCount.other(a0)
        }
        strings.configurationPageShowMap = Words.configurationPageShowMap
        strings.configurationPageUpdateButton = Words.configurationPageUpdateButton
        strings.configurationPageDownloadBackup = Words.configurationPageDownloadBackup
        strings.configurationPageDownloadBackupDescription = Words.configurationPageDownloadBackupDescription
        strings.configurationPageDownloadBackupAction = Words.configurationPageDownloadBackupAction
        strings.configurationPageBackupFailed = Words.configurationPageBackupFailed
        strings.configurationPageBackupIncompleteTitle = Words.configurationPageBackupIncompleteTitle
        strings.configurationPageBackupIncompleteText = Words.configurationPageBackupIncompleteText
        strings.configurationPageMigrateRadio = Words.configurationPageMigrateRadio
        strings.configurationPageMigrateRadioDescription = Words.configurationPageMigrateRadioDescription
        strings.configurationPageMigrateRadioAction = Words.configurationPageMigrateRadioAction
        strings.configurationPageGroupMembersAssumeStateLabel = Words.configurationPageGroupMembersAssumeStateLabel
        strings.configurationPageEnableIdentifyOnJoinLabel = Words.configurationPageEnableIdentifyOnJoinLabel
        strings.configurationPageDefaultLightTransitionLabel = Words.configurationPageDefaultLightTransitionLabel
        strings.configurationPageEnhancedLightTransitionLabel = Words.configurationPageEnhancedLightTransitionLabel
        strings.configurationPageLightTransitioningFlagLabel = Words.configurationPageLightTransitioningFlagLabel
        strings.configurationPageConsiderUnavailableMainsLabel = Words.configurationPageConsiderUnavailableMainsLabel
        strings.configurationPageConsiderUnavailableBatteryLabel =
            Words.configurationPageConsiderUnavailableBatteryLabel
        strings.configurationPageEnableMainsStartupPollingLabel = Words.configurationPageEnableMainsStartupPollingLabel
        strings.configurationPageMyNetworkTitle = Words.configurationPageMyNetworkTitle
        strings.configurationPageOptionsTitle = Words.configurationPageOptionsTitle
        strings.configurationPageOptionsDescription = Words.configurationPageOptionsDescription
        strings.configurationPageNetworkInfoTitle = Words.configurationPageNetworkInfoTitle
        strings.configurationPageNetworkInfoDescription = Words.configurationPageNetworkInfoDescription
        strings.configurationPageNetworkHealthTitle = Words.configurationPageNetworkHealthTitle
        strings.configurationPageNetworkHealthDescription = Words.configurationPageNetworkHealthDescription
        strings.configurationPageNetworkHealthAttention = { a0 in
            a0 == 1
                ? Words.ConfigurationPageNetworkHealthAttention.one(a0)
                : Words.ConfigurationPageNetworkHealthAttention.other(a0)
        }
        strings.configurationPageBackupRestoreTitle = Words.configurationPageBackupRestoreTitle
        strings.configurationPageBackupRestoreDescriptionShort = Words.configurationPageBackupRestoreDescriptionShort
        strings.configurationPageBackupRestoreDescription = Words.configurationPageBackupRestoreDescription
        strings.configurationPageGroupMembersAssumeStateDescription =
            Words.configurationPageGroupMembersAssumeStateDescription
        strings.configurationPageEnableIdentifyOnJoinDescription =
            Words.configurationPageEnableIdentifyOnJoinDescription
        strings.configurationPageChannelDescription = Words.configurationPageChannelDescription
        strings.configurationPageDefaultLightTransitionDescription =
            Words.configurationPageDefaultLightTransitionDescription
        strings.configurationPageEnhancedLightTransitionDescription =
            Words.configurationPageEnhancedLightTransitionDescription
        strings.configurationPageLightTransitioningFlagDescription =
            Words.configurationPageLightTransitioningFlagDescription
        strings.configurationPageConsiderUnavailableMainsDescription =
            Words.configurationPageConsiderUnavailableMainsDescription
        strings.configurationPageConsiderUnavailableBatteryDescription =
            Words.configurationPageConsiderUnavailableBatteryDescription
        strings.configurationPageEnableMainsStartupPollingDescription =
            Words.configurationPageEnableMainsStartupPollingDescription
        strings.configurationPageChannelLabel = Words.configurationPageChannelLabel
        strings.configurationPageRadioType = Words.configurationPageRadioType
        strings.configurationPageSerialPort = Words.configurationPageSerialPort
        strings.configurationPageBaudrate = Words.configurationPageBaudrate
        strings.configurationPageCustomSeconds = Words.configurationPageCustomSeconds
        strings.configurationPageTimeout30Min = { Words.configurationPageTimeout30Min($0) }
        strings.configurationPageTimeout1Hour = { Words.configurationPageTimeout1Hour($0) }
        strings.configurationPageTimeout2Hours = { Words.configurationPageTimeout2Hours($0) }
        strings.configurationPageTimeout6Hours = { Words.configurationPageTimeout6Hours($0) }
        strings.configurationPageTimeout12Hours = { Words.configurationPageTimeout12Hours($0) }
        strings.configurationPageTimeout24Hours = { Words.configurationPageTimeout24Hours($0) }
        strings.configurationPageTimeoutDefault = Words.configurationPageTimeoutDefault
        strings.configurationPageTimeoutCustom = Words.configurationPageTimeoutCustom
        strings.configurationPageChangeChannel = Words.configurationPageChangeChannel
        strings.configurationPageChannelDialogTitle = Words.configurationPageChannelDialogTitle
        strings.configurationPageChannelDialogText = Words.configurationPageChannelDialogText
        strings.networkHealthTitle = Words.networkHealthTitle
        strings.networkHealthLoadingError = Words.networkHealthLoadingError
        strings.networkHealthNetworkTitle = Words.networkHealthNetworkTitle
        strings.networkHealthSnapshot = Words.networkHealthSnapshot
        strings.networkHealthSignalStrong = { Words.networkHealthSignalStrong($0) }
        strings.networkHealthSignalFair = { Words.networkHealthSignalFair($0) }
        strings.networkHealthSignalWeak = { Words.networkHealthSignalWeak($0) }
        strings.networkHealthSignalOffline = { Words.networkHealthSignalOffline($0) }
        strings.networkHealthUpdated = { Words.networkHealthUpdated($0) }
        strings.networkHealthLqiValue = { Words.networkHealthLqiValue($0) }
        strings.networkHealthAttentionTitle = { a0 in
            a0 == 1
                ? Words.NetworkHealthAttentionTitle.one(a0)
                : Words.NetworkHealthAttentionTitle.other(a0)
        }
        strings.networkHealthWorthALook = Words.networkHealthWorthALook
        strings.networkHealthNoDevices = Words.networkHealthNoDevices
        strings.networkHealthViaRouter = { Words.networkHealthViaRouter($0) }
        strings.networkHealthLastSeen = { Words.networkHealthLastSeen($0) }
        strings.networkHealthJoined = { Words.networkHealthJoined($0) }
        strings.networkHealthPowerMains = Words.networkHealthPowerMains
        strings.networkHealthPowerBattery = Words.networkHealthPowerBattery
        strings.networkHealthOffline = Words.networkHealthOffline
        strings.networkHealthSetupUnfinished = Words.networkHealthSetupUnfinished
        strings.networkHealthWeakSignal = Words.networkHealthWeakSignal
        strings.networkHealthWeakSignalCount = { a0 in
            a0 == 1
                ? Words.NetworkHealthWeakSignalCount.one(a0)
                : Words.NetworkHealthWeakSignalCount.other(a0)
        }
        strings.networkHealthWeakSignalAdvice = Words.networkHealthWeakSignalAdvice
        strings.networkHealthWeakSignalTip = Words.networkHealthWeakSignalTip
        strings.networkHealthLowBattery = Words.networkHealthLowBattery
        strings.networkHealthLowBatteryCount = { a0 in
            a0 == 1
                ? Words.NetworkHealthLowBatteryCount.one(a0)
                : Words.NetworkHealthLowBatteryCount.other(a0)
        }
        strings.networkHealthLowBatteryAdvice = Words.networkHealthLowBatteryAdvice
        strings.networkHealthLowBatteryTip = Words.networkHealthLowBatteryTip
        strings.networkHealthShowMap = Words.networkHealthShowMap
        strings.addDevicePageSpinner = Words.addDevicePageSpinner
        strings.addDevicePagePairingMode = { Words.addDevicePagePairingMode($0) }
        strings.addDevicePagePairingModeLink = Words.addDevicePagePairingModeLink
        strings.addDevicePageDiscoveredText = Words.addDevicePageDiscoveredText
        strings.addDevicePageNoDevicesFound = Words.addDevicePageNoDevicesFound
        strings.addDevicePageSearchAgain = Words.addDevicePageSearchAgain
        strings.devicePageHeading = Words.devicePageHeading
        strings.devicePageInformation = Words.devicePageInformation
        strings.devicePageIeee = Words.devicePageIeee
        strings.devicePageNwk = Words.devicePageNwk
        strings.devicePageSrcId = Words.devicePageSrcId
        strings.devicePageBindingsError = Words.devicePageBindingsError
        strings.devicePageNoBindings = Words.devicePageNoBindings
        strings.devicePageNotFound = Words.devicePageNotFound
        strings.devicePageTabsClusters = Words.devicePageTabsClusters
        strings.devicePageTabsBindings = Words.devicePageTabsBindings
        strings.devicePageTabsSignature = Words.devicePageTabsSignature
        strings.devicePageTabsNeighbors = Words.devicePageTabsNeighbors
        strings.devicePageTabDescriptionsSignature = Words.devicePageTabDescriptionsSignature
        strings.devicePageTabDescriptionsNeighbors = Words.devicePageTabDescriptionsNeighbors
        strings.addDevice = Words.addDevice
        strings.clustersHeader = Words.clustersHeader
        strings.clustersChangeCluster = Words.clustersChangeCluster
        strings.clustersClusterDescription = { Words.clustersClusterDescription($0, $1, $2) }
        strings.clustersLoadFailed = Words.clustersLoadFailed
        strings.clustersNoClusters = Words.clustersNoClusters
        strings.clustersTabsAttributes = Words.clustersTabsAttributes
        strings.clustersTabsCommands = Words.clustersTabsCommands
        strings.clusterAttributesHeader = Words.clusterAttributesHeader
        strings.clusterAttributesIntroduction = Words.clusterAttributesIntroduction
        strings.clusterAttributesAttributesOfCluster = Words.clusterAttributesAttributesOfCluster
        strings.clusterAttributesReadZigbeeAttribute = Words.clusterAttributesReadZigbeeAttribute
        strings.clusterAttributesWriteZigbeeAttribute = Words.clusterAttributesWriteZigbeeAttribute
        strings.clusterCommandsHeader = Words.clusterCommandsHeader
        strings.clusterCommandsIntroduction = Words.clusterCommandsIntroduction
        strings.clusterCommandsCommandsOfCluster = Words.clusterCommandsCommandsOfCluster
        strings.clusterCommandsIssueZigbeeCommand = Words.clusterCommandsIssueZigbeeCommand
        strings.clusterCommandsHelpCommandDropdown = Words.clusterCommandsHelpCommandDropdown
        strings.devicePairingCardPaired = Words.devicePairingCardPaired
        strings.devicePairingCardPairedStatusText = Words.devicePairingCardPairedStatusText
        strings.devicePairingCardInterviewComplete = Words.devicePairingCardInterviewComplete
        strings.devicePairingCardInterviewCompleteStatusText = Words.devicePairingCardInterviewCompleteStatusText
        strings.devicePairingCardConfigured = Words.devicePairingCardConfigured
        strings.devicePairingCardConfiguredStatusText = Words.devicePairingCardConfiguredStatusText
        strings.devicePairingCardInitialized = Words.devicePairingCardInitialized
        strings.devicePairingCardInitializedStatusText = Words.devicePairingCardInitializedStatusText
        strings.networkCaption = Words.networkCaption
        strings.groupsAddGroup = Words.groupsAddGroup
        strings.groupsCaption = Words.groupsCaption
        strings.groupsGroups = Words.groupsGroups
        strings.groupsGroupId = Words.groupsGroupId
        strings.groupsMembers = Words.groupsMembers
        strings.groupsGroupInfo = Words.groupsGroupInfo
        strings.groupsGroupDetails = Words.groupsGroupDetails
        strings.groupsGroupNotFound = Words.groupsGroupNotFound
        strings.groupsAddMembers = Words.groupsAddMembers
        strings.groupsRemoveMembers = Words.groupsRemoveMembers
        strings.groupsRemovingMembers = Words.groupsRemovingMembers
        strings.groupsNoMembers = Words.groupsNoMembers
        strings.groupsNoDevicesFound = Words.groupsNoDevicesFound
        strings.groupsNoDevicesToAdd = Words.groupsNoDevicesToAdd
        strings.groupsNoEntities = Words.groupsNoEntities
        strings.groupsEntityCount = { Words.groupsEntityCount($0) }
        strings.groupsEntityCountPlural = { Words.groupsEntityCountPlural($0) }
        strings.groupsOpenDevice = Words.groupsOpenDevice
        strings.groupsCreateGroupDetails = Words.groupsCreateGroupDetails
        strings.groupsGroupNamePlaceholder = Words.groupsGroupNamePlaceholder
        strings.groupsGroupIdPlaceholder = Words.groupsGroupIdPlaceholder
        strings.groupsCreateGroup = Words.groupsCreateGroup
        strings.groupsCreate = Words.groupsCreate
        strings.groupsCreatingGroup = Words.groupsCreatingGroup
        strings.groupsDelete = Words.groupsDelete
        strings.groupsEndpoint = Words.groupsEndpoint
        strings.groupsAssociatedEntities = Words.groupsAssociatedEntities
        strings.groupsNoAssociatedEntities = Words.groupsNoAssociatedEntities
        strings.groupsLoadFailed = Words.groupsLoadFailed
        strings.visualizationHeader = Words.visualizationHeader
        strings.visualizationCaption = Words.visualizationCaption
        strings.visualizationRefreshTopology = Words.visualizationRefreshTopology
        strings.visualizationDevice = Words.visualizationDevice
        strings.visualizationDeviceType = Words.visualizationDeviceType
        strings.visualizationDeviceNotInDb = Words.visualizationDeviceNotInDb
        strings.visualizationArea = Words.visualizationArea
        strings.visualizationCoordinator = Words.visualizationCoordinator
        strings.visualizationRouter = Words.visualizationRouter
        strings.visualizationEndDevice = Words.visualizationEndDevice
        strings.visualizationGreenPower = Words.visualizationGreenPower
        strings.visualizationOffline = Words.visualizationOffline
        strings.visualizationUnknownParent = Words.visualizationUnknownParent
        strings.deviceBindingHeader = Words.deviceBindingHeader
        strings.deviceBindingIntroduction = Words.deviceBindingIntroduction
        strings.deviceBindingBind = Words.deviceBindingBind
        strings.deviceBindingUnbind = Words.deviceBindingUnbind
        strings.deviceBindingPickerLabel = Words.deviceBindingPickerLabel
        strings.groupBindingHeader = Words.groupBindingHeader
        strings.groupBindingIntroduction = Words.groupBindingIntroduction
        strings.groupBindingGroupPickerLabel = Words.groupBindingGroupPickerLabel
        strings.groupBindingGroupPickerHelp = Words.groupBindingGroupPickerHelp
        strings.groupBindingClusterSelectionHelp = Words.groupBindingClusterSelectionHelp
        strings.groupBindingBindButtonLabel = Words.groupBindingBindButtonLabel
        strings.groupBindingUnbindButtonLabel = Words.groupBindingUnbindButtonLabel
        strings.groupBindingBindButtonHelp = Words.groupBindingBindButtonHelp
        strings.groupBindingUnbindButtonHelp = Words.groupBindingUnbindButtonHelp
        strings.neighborsName = Words.neighborsName
        strings.neighborsLqi = Words.neighborsLqi
        strings.neighborsRelationship = Words.neighborsRelationship
        strings.neighborsDepth = Words.neighborsDepth
        strings.neighborsLoadFailed = Words.neighborsLoadFailed
        strings.neighborsNoNeighbors = Words.neighborsNoNeighbors
        strings.changeChannelDialogTitle = Words.changeChannelDialogTitle
        strings.changeChannelDialogNewChannel = Words.changeChannelDialogNewChannel
        strings.changeChannelDialogChangeChannel = Words.changeChannelDialogChangeChannel
        strings.changeChannelDialogMigrationWarningTitle = Words.changeChannelDialogMigrationWarningTitle
        strings.changeChannelDialogMigrationWarning = Words.changeChannelDialogMigrationWarning
        strings.changeChannelDialogDescription = Words.changeChannelDialogDescription
        strings.changeChannelDialogSmartExplanation = Words.changeChannelDialogSmartExplanation
        strings.changeChannelDialogChannelHasBeenChanged = Words.changeChannelDialogChannelHasBeenChanged
        strings.changeChannelDialogDevicesWillRejoin = Words.changeChannelDialogDevicesWillRejoin
        strings.changeChannelDialogChannelAuto = Words.changeChannelDialogChannelAuto
        strings.deviceInfoManuf = { Words.deviceInfoManuf($0) }
        strings.deviceInfoNoArea = Words.deviceInfoNoArea
        strings.deviceInfoDeviceSignature = Words.deviceInfoDeviceSignature
        strings.deviceInfoDeviceChildren = Words.deviceInfoDeviceChildren
        strings.deviceInfoButtonsAdd = Words.deviceInfoButtonsAdd
        strings.deviceInfoButtonsRemove = Words.deviceInfoButtonsRemove
        strings.deviceInfoButtonsManage = Words.deviceInfoButtonsManage
        strings.deviceInfoButtonsReconfigure = Words.deviceInfoButtonsReconfigure
        strings.deviceInfoButtonsViewNetwork = Words.deviceInfoButtonsViewNetwork
        strings.deviceInfoServicesReconfigure = Words.deviceInfoServicesReconfigure
        strings.deviceInfoServicesUpdateDeviceName = Words.deviceInfoServicesUpdateDeviceName
        strings.deviceInfoServicesRemove = Words.deviceInfoServicesRemove
        strings.deviceInfoServicesZigbeeInformation = Words.deviceInfoServicesZigbeeInformation
        strings.deviceInfoConfirmationsRemoveTitle = Words.deviceInfoConfirmationsRemoveTitle
        strings.deviceInfoConfirmationsRemoveText = Words.deviceInfoConfirmationsRemoveText
        strings.deviceInfoQuirk = Words.deviceInfoQuirk
        strings.deviceInfoLastSeen = Words.deviceInfoLastSeen
        strings.deviceInfoPowerSource = Words.deviceInfoPowerSource
        strings.deviceInfoUnknown = Words.deviceInfoUnknown
        strings.deviceInfoZhaDeviceCardDeviceNamePlaceholder = Words.deviceInfoZhaDeviceCardDeviceNamePlaceholder
        strings.reconfigureHeading = Words.reconfigureHeading
        strings.reconfigureConfiguringAlt = Words.reconfigureConfiguringAlt
        strings.reconfigureIntroduction = Words.reconfigureIntroduction
        strings.reconfigureBatteryDeviceWarning = Words.reconfigureBatteryDeviceWarning
        strings.reconfigureRunInBackground = Words.reconfigureRunInBackground
        strings.reconfigureStartReconfiguration = Words.reconfigureStartReconfiguration
        strings.reconfigureInProgress = Words.reconfigureInProgress
        strings.reconfigureConfigurationFailed = Words.reconfigureConfigurationFailed
        strings.reconfigureConfigurationComplete = Words.reconfigureConfigurationComplete
        strings.reconfigureButtonShow = Words.reconfigureButtonShow
        strings.reconfigureButtonHide = Words.reconfigureButtonHide
        strings.reconfigureClusterHeader = Words.reconfigureClusterHeader
        strings.reconfigureBindHeader = Words.reconfigureBindHeader
        strings.reconfigureReportingHeader = Words.reconfigureReportingHeader
        strings.reconfigureAttribute = Words.reconfigureAttribute
        strings.reconfigureMinMaxChange = Words.reconfigureMinMaxChange
        strings.entryStateLoaded = Words.entryStateLoaded
        strings.entryStateSetupError = Words.entryStateSetupError
        strings.entryStateMigrationError = Words.entryStateMigrationError
        strings.entryStateSetupRetry = Words.entryStateSetupRetry
        strings.entryStateNotLoaded = Words.entryStateNotLoaded
        strings.entryStateFailedUnload = Words.entryStateFailedUnload
        strings.entryStateSetupInProgress = Words.entryStateSetupInProgress
        strings.entryStateUnloadInProgress = Words.entryStateUnloadInProgress
        return strings
    }
}
