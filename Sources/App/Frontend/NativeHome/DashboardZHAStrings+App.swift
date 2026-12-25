import HADashboardPanelsKit
import Shared

extension DashboardZHAStrings {
    /// The Zigbee panel's words in the user's language, from the app's translations.
    static var app: DashboardZHAStrings {
        var strings = DashboardZHAStrings()
        strings.commonClusters = FrontendStrings.uiPanelConfigZhaCommonClusters
        strings.commonManufacturerCodeOverride = FrontendStrings.uiPanelConfigZhaCommonManufacturerCodeOverride
        strings.commonValue = FrontendStrings.uiPanelConfigZhaCommonValue
        strings.configurationPageStatusTitle = FrontendStrings.uiPanelConfigZhaConfigurationPageStatusTitle
        strings.configurationPageStatusOnline = FrontendStrings.uiPanelConfigZhaConfigurationPageStatusOnline
        strings.configurationPageStatusOffline = FrontendStrings.uiPanelConfigZhaConfigurationPageStatusOffline
        strings.configurationPageDevices = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigZhaConfigurationPageDevices,
            ["count": $0]
        ) }
        strings.configurationPageDevicesOffline = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigZhaConfigurationPageDevicesOffline,
            ["count": $0]
        ) }
        strings.configurationPageDeviceCount = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigZhaConfigurationPageDeviceCount,
            ["count": $0]
        ) }
        strings.configurationPageEntityCount = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigZhaConfigurationPageEntityCount,
            ["count": $0]
        ) }
        strings.configurationPageGroupCount = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigZhaConfigurationPageGroupCount,
            ["count": $0]
        ) }
        strings.configurationPageShowMap = FrontendStrings.uiPanelConfigZhaConfigurationPageShowMap
        strings.configurationPageUpdateButton = FrontendStrings.uiPanelConfigZhaConfigurationPageUpdateButton
        strings.configurationPageDownloadBackup = FrontendStrings.uiPanelConfigZhaConfigurationPageDownloadBackup
        strings.configurationPageDownloadBackupDescription = FrontendStrings
            .uiPanelConfigZhaConfigurationPageDownloadBackupDescription
        strings.configurationPageDownloadBackupAction = FrontendStrings
            .uiPanelConfigZhaConfigurationPageDownloadBackupAction
        strings.configurationPageBackupFailed = FrontendStrings.uiPanelConfigZhaConfigurationPageBackupFailed
        strings.configurationPageBackupIncompleteTitle = FrontendStrings
            .uiPanelConfigZhaConfigurationPageBackupIncompleteTitle
        strings.configurationPageBackupIncompleteText = FrontendStrings
            .uiPanelConfigZhaConfigurationPageBackupIncompleteText
        strings.configurationPageMigrateRadio = FrontendStrings.uiPanelConfigZhaConfigurationPageMigrateRadio
        strings.configurationPageMigrateRadioDescription = FrontendStrings
            .uiPanelConfigZhaConfigurationPageMigrateRadioDescription
        strings.configurationPageMigrateRadioAction = FrontendStrings
            .uiPanelConfigZhaConfigurationPageMigrateRadioAction
        strings.configurationPageGroupMembersAssumeStateLabel = FrontendStrings
            .uiPanelConfigZhaConfigurationPageGroupMembersAssumeStateLabel
        strings.configurationPageEnableIdentifyOnJoinLabel = FrontendStrings
            .uiPanelConfigZhaConfigurationPageEnableIdentifyOnJoinLabel
        strings.configurationPageDefaultLightTransitionLabel = FrontendStrings
            .uiPanelConfigZhaConfigurationPageDefaultLightTransitionLabel
        strings.configurationPageEnhancedLightTransitionLabel = FrontendStrings
            .uiPanelConfigZhaConfigurationPageEnhancedLightTransitionLabel
        strings.configurationPageLightTransitioningFlagLabel = FrontendStrings
            .uiPanelConfigZhaConfigurationPageLightTransitioningFlagLabel
        strings.configurationPageConsiderUnavailableMainsLabel = FrontendStrings
            .uiPanelConfigZhaConfigurationPageConsiderUnavailableMainsLabel
        strings.configurationPageConsiderUnavailableBatteryLabel =
            FrontendStrings.uiPanelConfigZhaConfigurationPageConsiderUnavailableBatteryLabel
        strings.configurationPageEnableMainsStartupPollingLabel = FrontendStrings
            .uiPanelConfigZhaConfigurationPageEnableMainsStartupPollingLabel
        strings.configurationPageMyNetworkTitle = FrontendStrings.uiPanelConfigZhaConfigurationPageMyNetworkTitle
        strings.configurationPageOptionsTitle = FrontendStrings.uiPanelConfigZhaConfigurationPageOptionsTitle
        strings.configurationPageOptionsDescription = FrontendStrings
            .uiPanelConfigZhaConfigurationPageOptionsDescription
        strings.configurationPageNetworkInfoTitle = FrontendStrings.uiPanelConfigZhaConfigurationPageNetworkInfoTitle
        strings.configurationPageNetworkInfoDescription = FrontendStrings
            .uiPanelConfigZhaConfigurationPageNetworkInfoDescription
        strings.configurationPageNetworkHealthTitle = FrontendStrings
            .uiPanelConfigZhaConfigurationPageNetworkHealthTitle
        strings.configurationPageNetworkHealthDescription = FrontendStrings
            .uiPanelConfigZhaConfigurationPageNetworkHealthDescription
        strings.configurationPageNetworkHealthAttention = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigZhaConfigurationPageNetworkHealthAttention,
            ["count": $0]
        ) }
        strings.configurationPageBackupRestoreTitle = FrontendStrings
            .uiPanelConfigZhaConfigurationPageBackupRestoreTitle
        strings.configurationPageBackupRestoreDescriptionShort = FrontendStrings
            .uiPanelConfigZhaConfigurationPageBackupRestoreDescriptionShort
        strings.configurationPageBackupRestoreDescription = FrontendStrings
            .uiPanelConfigZhaConfigurationPageBackupRestoreDescription
        strings.configurationPageGroupMembersAssumeStateDescription =
            FrontendStrings.uiPanelConfigZhaConfigurationPageGroupMembersAssumeStateDescription
        strings.configurationPageEnableIdentifyOnJoinDescription =
            FrontendStrings.uiPanelConfigZhaConfigurationPageEnableIdentifyOnJoinDescription
        strings.configurationPageChannelDescription = FrontendStrings
            .uiPanelConfigZhaConfigurationPageChannelDescription
        strings.configurationPageDefaultLightTransitionDescription =
            FrontendStrings.uiPanelConfigZhaConfigurationPageDefaultLightTransitionDescription
        strings.configurationPageEnhancedLightTransitionDescription =
            FrontendStrings.uiPanelConfigZhaConfigurationPageEnhancedLightTransitionDescription
        strings.configurationPageLightTransitioningFlagDescription =
            FrontendStrings.uiPanelConfigZhaConfigurationPageLightTransitioningFlagDescription
        strings.configurationPageConsiderUnavailableMainsDescription =
            FrontendStrings.uiPanelConfigZhaConfigurationPageConsiderUnavailableMainsDescription
        strings.configurationPageConsiderUnavailableBatteryDescription =
            FrontendStrings.uiPanelConfigZhaConfigurationPageConsiderUnavailableBatteryDescription
        strings.configurationPageEnableMainsStartupPollingDescription =
            FrontendStrings.uiPanelConfigZhaConfigurationPageEnableMainsStartupPollingDescription
        strings.configurationPageChannelLabel = FrontendStrings.uiPanelConfigZhaConfigurationPageChannelLabel
        strings.configurationPageRadioType = FrontendStrings.uiPanelConfigZhaConfigurationPageRadioType
        strings.configurationPageSerialPort = FrontendStrings.uiPanelConfigZhaConfigurationPageSerialPort
        strings.configurationPageBaudrate = FrontendStrings.uiPanelConfigZhaConfigurationPageBaudrate
        strings.configurationPageCustomSeconds = FrontendStrings.uiPanelConfigZhaConfigurationPageCustomSeconds
        strings.configurationPageTimeout30Min = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigZhaConfigurationPageTimeout30Min,
            ["default": $0]
        ) }
        strings.configurationPageTimeout1Hour = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigZhaConfigurationPageTimeout1Hour,
            ["default": $0]
        ) }
        strings.configurationPageTimeout2Hours = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigZhaConfigurationPageTimeout2Hours,
            ["default": $0]
        ) }
        strings.configurationPageTimeout6Hours = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigZhaConfigurationPageTimeout6Hours,
            ["default": $0]
        ) }
        strings.configurationPageTimeout12Hours = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigZhaConfigurationPageTimeout12Hours,
            ["default": $0]
        ) }
        strings.configurationPageTimeout24Hours = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigZhaConfigurationPageTimeout24Hours,
            ["default": $0]
        ) }
        strings.configurationPageTimeoutDefault = FrontendStrings.uiPanelConfigZhaConfigurationPageTimeoutDefault
        strings.configurationPageTimeoutCustom = FrontendStrings.uiPanelConfigZhaConfigurationPageTimeoutCustom
        strings.configurationPageChangeChannel = FrontendStrings.uiPanelConfigZhaConfigurationPageChangeChannel
        strings.configurationPageChannelDialogTitle = FrontendStrings
            .uiPanelConfigZhaConfigurationPageChannelDialogTitle
        strings.configurationPageChannelDialogText = FrontendStrings.uiPanelConfigZhaConfigurationPageChannelDialogText
        strings.networkHealthTitle = FrontendStrings.uiPanelConfigZhaNetworkHealthTitle
        strings.networkHealthLoadingError = FrontendStrings.uiPanelConfigZhaNetworkHealthLoadingError
        strings.networkHealthNetworkTitle = FrontendStrings.uiPanelConfigZhaNetworkHealthNetworkTitle
        strings.networkHealthSnapshot = FrontendStrings.uiPanelConfigZhaNetworkHealthSnapshot
        strings.networkHealthSignalStrong = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigZhaNetworkHealthSignalStrong,
            ["count": $0]
        ) }
        strings.networkHealthSignalFair = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigZhaNetworkHealthSignalFair,
            ["count": $0]
        ) }
        strings.networkHealthSignalWeak = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigZhaNetworkHealthSignalWeak,
            ["count": $0]
        ) }
        strings.networkHealthSignalOffline = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigZhaNetworkHealthSignalOffline,
            ["count": $0]
        ) }
        strings.networkHealthUpdated = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigZhaNetworkHealthUpdated,
            ["relative_time": $0]
        ) }
        strings.networkHealthLqiValue = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigZhaNetworkHealthLqiValue,
            ["lqi": $0]
        ) }
        strings.networkHealthAttentionTitle = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigZhaNetworkHealthAttentionTitle,
            ["count": $0]
        ) }
        strings.networkHealthWorthALook = FrontendStrings.uiPanelConfigZhaNetworkHealthWorthALook
        strings.networkHealthNoDevices = FrontendStrings.uiPanelConfigZhaNetworkHealthNoDevices
        strings.networkHealthViaRouter = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigZhaNetworkHealthViaRouter,
            ["router": $0]
        ) }
        strings.networkHealthLastSeen = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigZhaNetworkHealthLastSeen,
            ["time": $0]
        ) }
        strings.networkHealthJoined = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigZhaNetworkHealthJoined,
            ["time": $0]
        ) }
        strings.networkHealthPowerMains = FrontendStrings.uiPanelConfigZhaNetworkHealthPowerMains
        strings.networkHealthPowerBattery = FrontendStrings.uiPanelConfigZhaNetworkHealthPowerBattery
        strings.networkHealthOffline = FrontendStrings.uiPanelConfigZhaNetworkHealthOffline
        strings.networkHealthSetupUnfinished = FrontendStrings.uiPanelConfigZhaNetworkHealthSetupUnfinished
        strings.networkHealthWeakSignal = FrontendStrings.uiPanelConfigZhaNetworkHealthWeakSignal
        strings.networkHealthWeakSignalCount = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigZhaNetworkHealthWeakSignalCount,
            ["count": $0]
        ) }
        strings.networkHealthWeakSignalAdvice = FrontendStrings.uiPanelConfigZhaNetworkHealthWeakSignalAdvice
        strings.networkHealthWeakSignalTip = FrontendStrings.uiPanelConfigZhaNetworkHealthWeakSignalTip
        strings.networkHealthLowBattery = FrontendStrings.uiPanelConfigZhaNetworkHealthLowBattery
        strings.networkHealthLowBatteryCount = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigZhaNetworkHealthLowBatteryCount,
            ["count": $0]
        ) }
        strings.networkHealthLowBatteryAdvice = FrontendStrings.uiPanelConfigZhaNetworkHealthLowBatteryAdvice
        strings.networkHealthLowBatteryTip = FrontendStrings.uiPanelConfigZhaNetworkHealthLowBatteryTip
        strings.networkHealthShowMap = FrontendStrings.uiPanelConfigZhaNetworkHealthShowMap
        strings.addDevicePageSpinner = FrontendStrings.uiPanelConfigZhaAddDevicePageSpinner
        strings.addDevicePagePairingMode = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigZhaAddDevicePagePairingMode,
            ["documentation_link": $0]
        ) }
        strings.addDevicePagePairingModeLink = FrontendStrings.uiPanelConfigZhaAddDevicePagePairingModeLink
        strings.addDevicePageDiscoveredText = FrontendStrings.uiPanelConfigZhaAddDevicePageDiscoveredText
        strings.addDevicePageNoDevicesFound = FrontendStrings.uiPanelConfigZhaAddDevicePageNoDevicesFound
        strings.addDevicePageSearchAgain = FrontendStrings.uiPanelConfigZhaAddDevicePageSearchAgain
        strings.devicePageHeading = FrontendStrings.uiPanelConfigZhaDevicePageHeading
        strings.devicePageInformation = FrontendStrings.uiPanelConfigZhaDevicePageInformation
        strings.devicePageIeee = FrontendStrings.uiPanelConfigZhaDevicePageIeee
        strings.devicePageNwk = FrontendStrings.uiPanelConfigZhaDevicePageNwk
        strings.devicePageSrcId = FrontendStrings.uiPanelConfigZhaDevicePageSrcId
        strings.devicePageBindingsError = FrontendStrings.uiPanelConfigZhaDevicePageBindingsError
        strings.devicePageNoBindings = FrontendStrings.uiPanelConfigZhaDevicePageNoBindings
        strings.devicePageNotFound = FrontendStrings.uiPanelConfigZhaDevicePageNotFound
        strings.devicePageTabsClusters = FrontendStrings.uiPanelConfigZhaDevicePageTabsClusters
        strings.devicePageTabsBindings = FrontendStrings.uiPanelConfigZhaDevicePageTabsBindings
        strings.devicePageTabsSignature = FrontendStrings.uiPanelConfigZhaDevicePageTabsSignature
        strings.devicePageTabsNeighbors = FrontendStrings.uiPanelConfigZhaDevicePageTabsNeighbors
        strings.devicePageTabDescriptionsSignature = FrontendStrings.uiPanelConfigZhaDevicePageTabDescriptionsSignature
        strings.devicePageTabDescriptionsNeighbors = FrontendStrings.uiPanelConfigZhaDevicePageTabDescriptionsNeighbors
        strings.addDevice = FrontendStrings.uiPanelConfigZhaAddDevice
        strings.clustersHeader = FrontendStrings.uiPanelConfigZhaClustersHeader
        strings.clustersChangeCluster = FrontendStrings.uiPanelConfigZhaClustersChangeCluster
        strings.clustersClusterDescription = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigZhaClustersClusterDescription,
            ["endpoint": $0, "id": $1, "type": $2]
        ) }
        strings.clustersLoadFailed = FrontendStrings.uiPanelConfigZhaClustersLoadFailed
        strings.clustersNoClusters = FrontendStrings.uiPanelConfigZhaClustersNoClusters
        strings.clustersTabsAttributes = FrontendStrings.uiPanelConfigZhaClustersTabsAttributes
        strings.clustersTabsCommands = FrontendStrings.uiPanelConfigZhaClustersTabsCommands
        strings.clusterAttributesHeader = FrontendStrings.uiPanelConfigZhaClusterAttributesHeader
        strings.clusterAttributesIntroduction = FrontendStrings.uiPanelConfigZhaClusterAttributesIntroduction
        strings.clusterAttributesAttributesOfCluster = FrontendStrings
            .uiPanelConfigZhaClusterAttributesAttributesOfCluster
        strings.clusterAttributesReadZigbeeAttribute = FrontendStrings
            .uiPanelConfigZhaClusterAttributesReadZigbeeAttribute
        strings.clusterAttributesWriteZigbeeAttribute = FrontendStrings
            .uiPanelConfigZhaClusterAttributesWriteZigbeeAttribute
        strings.clusterCommandsHeader = FrontendStrings.uiPanelConfigZhaClusterCommandsHeader
        strings.clusterCommandsIntroduction = FrontendStrings.uiPanelConfigZhaClusterCommandsIntroduction
        strings.clusterCommandsCommandsOfCluster = FrontendStrings.uiPanelConfigZhaClusterCommandsCommandsOfCluster
        strings.clusterCommandsIssueZigbeeCommand = FrontendStrings.uiPanelConfigZhaClusterCommandsIssueZigbeeCommand
        strings.clusterCommandsHelpCommandDropdown = FrontendStrings.uiPanelConfigZhaClusterCommandsHelpCommandDropdown
        strings.devicePairingCardPaired = FrontendStrings.uiPanelConfigZhaDevicePairingCardPAIRED
        strings.devicePairingCardPairedStatusText = FrontendStrings.uiPanelConfigZhaDevicePairingCardPAIREDStatusText
        strings.devicePairingCardInterviewComplete = FrontendStrings.uiPanelConfigZhaDevicePairingCardINTERVIEWCOMPLETE
        strings.devicePairingCardInterviewCompleteStatusText = FrontendStrings
            .uiPanelConfigZhaDevicePairingCardINTERVIEWCOMPLETEStatusText
        strings.devicePairingCardConfigured = FrontendStrings.uiPanelConfigZhaDevicePairingCardCONFIGURED
        strings.devicePairingCardConfiguredStatusText = FrontendStrings
            .uiPanelConfigZhaDevicePairingCardCONFIGUREDStatusText
        strings.devicePairingCardInitialized = FrontendStrings.uiPanelConfigZhaDevicePairingCardINITIALIZED
        strings.devicePairingCardInitializedStatusText = FrontendStrings
            .uiPanelConfigZhaDevicePairingCardINITIALIZEDStatusText
        strings.networkCaption = FrontendStrings.uiPanelConfigZhaNetworkCaption
        strings.groupsAddGroup = FrontendStrings.uiPanelConfigZhaGroupsAddGroup
        strings.groupsCaption = FrontendStrings.uiPanelConfigZhaGroupsCaption
        strings.groupsGroups = FrontendStrings.uiPanelConfigZhaGroupsGroups
        strings.groupsGroupId = FrontendStrings.uiPanelConfigZhaGroupsGroupId
        strings.groupsMembers = FrontendStrings.uiPanelConfigZhaGroupsMembers
        strings.groupsGroupInfo = FrontendStrings.uiPanelConfigZhaGroupsGroupInfo
        strings.groupsGroupDetails = FrontendStrings.uiPanelConfigZhaGroupsGroupDetails
        strings.groupsGroupNotFound = FrontendStrings.uiPanelConfigZhaGroupsGroupNotFound
        strings.groupsAddMembers = FrontendStrings.uiPanelConfigZhaGroupsAddMembers
        strings.groupsRemoveMembers = FrontendStrings.uiPanelConfigZhaGroupsRemoveMembers
        strings.groupsRemovingMembers = FrontendStrings.uiPanelConfigZhaGroupsRemovingMembers
        strings.groupsNoMembers = FrontendStrings.uiPanelConfigZhaGroupsNoMembers
        strings.groupsNoDevicesFound = FrontendStrings.uiPanelConfigZhaGroupsNoDevicesFound
        strings.groupsNoDevicesToAdd = FrontendStrings.uiPanelConfigZhaGroupsNoDevicesToAdd
        strings.groupsNoEntities = FrontendStrings.uiPanelConfigZhaGroupsNoEntities
        strings.groupsEntityCount = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigZhaGroupsEntityCount,
            ["count": $0]
        ) }
        strings.groupsEntityCountPlural = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigZhaGroupsEntityCountPlural,
            ["count": $0]
        ) }
        strings.groupsOpenDevice = FrontendStrings.uiPanelConfigZhaGroupsOpenDevice
        strings.groupsCreateGroupDetails = FrontendStrings.uiPanelConfigZhaGroupsCreateGroupDetails
        strings.groupsGroupNamePlaceholder = FrontendStrings.uiPanelConfigZhaGroupsGroupNamePlaceholder
        strings.groupsGroupIdPlaceholder = FrontendStrings.uiPanelConfigZhaGroupsGroupIdPlaceholder
        strings.groupsCreateGroup = FrontendStrings.uiPanelConfigZhaGroupsCreateGroup
        strings.groupsCreate = FrontendStrings.uiPanelConfigZhaGroupsCreate
        strings.groupsCreatingGroup = FrontendStrings.uiPanelConfigZhaGroupsCreatingGroup
        strings.groupsDelete = FrontendStrings.uiPanelConfigZhaGroupsDelete
        strings.groupsEndpoint = FrontendStrings.uiPanelConfigZhaGroupsEndpoint
        strings.groupsAssociatedEntities = FrontendStrings.uiPanelConfigZhaGroupsAssociatedEntities
        strings.groupsNoAssociatedEntities = FrontendStrings.uiPanelConfigZhaGroupsNoAssociatedEntities
        strings.groupsLoadFailed = FrontendStrings.uiPanelConfigZhaGroupsLoadFailed
        strings.visualizationHeader = FrontendStrings.uiPanelConfigZhaVisualizationHeader
        strings.visualizationCaption = FrontendStrings.uiPanelConfigZhaVisualizationCaption
        strings.visualizationRefreshTopology = FrontendStrings.uiPanelConfigZhaVisualizationRefreshTopology
        strings.visualizationDevice = FrontendStrings.uiPanelConfigZhaVisualizationDevice
        strings.visualizationDeviceType = FrontendStrings.uiPanelConfigZhaVisualizationDeviceType
        strings.visualizationDeviceNotInDb = FrontendStrings.uiPanelConfigZhaVisualizationDeviceNotInDb
        strings.visualizationArea = FrontendStrings.uiPanelConfigZhaVisualizationArea
        strings.visualizationCoordinator = FrontendStrings.uiPanelConfigZhaVisualizationCoordinator
        strings.visualizationRouter = FrontendStrings.uiPanelConfigZhaVisualizationRouter
        strings.visualizationEndDevice = FrontendStrings.uiPanelConfigZhaVisualizationEndDevice
        strings.visualizationGreenPower = FrontendStrings.uiPanelConfigZhaVisualizationGreenPower
        strings.visualizationOffline = FrontendStrings.uiPanelConfigZhaVisualizationOffline
        strings.visualizationUnknownParent = FrontendStrings.uiPanelConfigZhaVisualizationUnknownParent
        strings.deviceBindingHeader = FrontendStrings.uiPanelConfigZhaDeviceBindingHeader
        strings.deviceBindingIntroduction = FrontendStrings.uiPanelConfigZhaDeviceBindingIntroduction
        strings.deviceBindingBind = FrontendStrings.uiPanelConfigZhaDeviceBindingBind
        strings.deviceBindingUnbind = FrontendStrings.uiPanelConfigZhaDeviceBindingUnbind
        strings.deviceBindingPickerLabel = FrontendStrings.uiPanelConfigZhaDeviceBindingPickerLabel
        strings.groupBindingHeader = FrontendStrings.uiPanelConfigZhaGroupBindingHeader
        strings.groupBindingIntroduction = FrontendStrings.uiPanelConfigZhaGroupBindingIntroduction
        strings.groupBindingGroupPickerLabel = FrontendStrings.uiPanelConfigZhaGroupBindingGroupPickerLabel
        strings.groupBindingGroupPickerHelp = FrontendStrings.uiPanelConfigZhaGroupBindingGroupPickerHelp
        strings.groupBindingClusterSelectionHelp = FrontendStrings.uiPanelConfigZhaGroupBindingClusterSelectionHelp
        strings.groupBindingBindButtonLabel = FrontendStrings.uiPanelConfigZhaGroupBindingBindButtonLabel
        strings.groupBindingUnbindButtonLabel = FrontendStrings.uiPanelConfigZhaGroupBindingUnbindButtonLabel
        strings.groupBindingBindButtonHelp = FrontendStrings.uiPanelConfigZhaGroupBindingBindButtonHelp
        strings.groupBindingUnbindButtonHelp = FrontendStrings.uiPanelConfigZhaGroupBindingUnbindButtonHelp
        strings.neighborsName = FrontendStrings.uiPanelConfigZhaNeighborsName
        strings.neighborsLqi = FrontendStrings.uiPanelConfigZhaNeighborsLqi
        strings.neighborsRelationship = FrontendStrings.uiPanelConfigZhaNeighborsRelationship
        strings.neighborsDepth = FrontendStrings.uiPanelConfigZhaNeighborsDepth
        strings.neighborsLoadFailed = FrontendStrings.uiPanelConfigZhaNeighborsLoadFailed
        strings.neighborsNoNeighbors = FrontendStrings.uiPanelConfigZhaNeighborsNoNeighbors
        strings.changeChannelDialogTitle = FrontendStrings.uiPanelConfigZhaChangeChannelDialogTitle
        strings.changeChannelDialogNewChannel = FrontendStrings.uiPanelConfigZhaChangeChannelDialogNewChannel
        strings.changeChannelDialogChangeChannel = FrontendStrings.uiPanelConfigZhaChangeChannelDialogChangeChannel
        strings.changeChannelDialogMigrationWarningTitle = FrontendStrings
            .uiPanelConfigZhaChangeChannelDialogMigrationWarningTitle
        strings.changeChannelDialogMigrationWarning = FrontendStrings
            .uiPanelConfigZhaChangeChannelDialogMigrationWarning
        strings.changeChannelDialogDescription = FrontendStrings.uiPanelConfigZhaChangeChannelDialogDescription
        strings.changeChannelDialogSmartExplanation = FrontendStrings
            .uiPanelConfigZhaChangeChannelDialogSmartExplanation
        strings.changeChannelDialogChannelHasBeenChanged = FrontendStrings
            .uiPanelConfigZhaChangeChannelDialogChannelHasBeenChanged
        strings.changeChannelDialogDevicesWillRejoin = FrontendStrings
            .uiPanelConfigZhaChangeChannelDialogDevicesWillRejoin
        strings.changeChannelDialogChannelAuto = FrontendStrings.uiPanelConfigZhaChangeChannelDialogChannelAuto
        strings.deviceInfoManuf = { FrontendStrings.format(
            FrontendStrings.uiDialogsZhaDeviceInfoManuf,
            ["manufacturer": $0]
        ) }
        strings.deviceInfoNoArea = FrontendStrings.uiDialogsZhaDeviceInfoNoArea
        strings.deviceInfoDeviceSignature = FrontendStrings.uiDialogsZhaDeviceInfoDeviceSignature
        strings.deviceInfoDeviceChildren = FrontendStrings.uiDialogsZhaDeviceInfoDeviceChildren
        strings.deviceInfoButtonsAdd = FrontendStrings.uiDialogsZhaDeviceInfoButtonsAdd
        strings.deviceInfoButtonsRemove = FrontendStrings.uiDialogsZhaDeviceInfoButtonsRemove
        strings.deviceInfoButtonsManage = FrontendStrings.uiDialogsZhaDeviceInfoButtonsManage
        strings.deviceInfoButtonsReconfigure = FrontendStrings.uiDialogsZhaDeviceInfoButtonsReconfigure
        strings.deviceInfoButtonsViewNetwork = FrontendStrings.uiDialogsZhaDeviceInfoButtonsViewNetwork
        strings.deviceInfoServicesReconfigure = FrontendStrings.uiDialogsZhaDeviceInfoServicesReconfigure
        strings.deviceInfoServicesUpdateDeviceName = FrontendStrings.uiDialogsZhaDeviceInfoServicesUpdateDeviceName
        strings.deviceInfoServicesRemove = FrontendStrings.uiDialogsZhaDeviceInfoServicesRemove
        strings.deviceInfoServicesZigbeeInformation = FrontendStrings.uiDialogsZhaDeviceInfoServicesZigbeeInformation
        strings.deviceInfoConfirmationsRemoveTitle = FrontendStrings.uiDialogsZhaDeviceInfoConfirmationsRemoveTitle
        strings.deviceInfoConfirmationsRemoveText = FrontendStrings.uiDialogsZhaDeviceInfoConfirmationsRemoveText
        strings.deviceInfoQuirk = FrontendStrings.uiDialogsZhaDeviceInfoQuirk
        strings.deviceInfoLastSeen = FrontendStrings.uiDialogsZhaDeviceInfoLastSeen
        strings.deviceInfoPowerSource = FrontendStrings.uiDialogsZhaDeviceInfoPowerSource
        strings.deviceInfoUnknown = FrontendStrings.uiDialogsZhaDeviceInfoUnknown
        strings.deviceInfoZhaDeviceCardDeviceNamePlaceholder = FrontendStrings
            .uiDialogsZhaDeviceInfoZhaDeviceCardDeviceNamePlaceholder
        strings.reconfigureHeading = FrontendStrings.uiDialogsZhaReconfigureDeviceHeading
        strings.reconfigureConfiguringAlt = FrontendStrings.uiDialogsZhaReconfigureDeviceConfiguringAlt
        strings.reconfigureIntroduction = FrontendStrings.uiDialogsZhaReconfigureDeviceIntroduction
        strings.reconfigureBatteryDeviceWarning = FrontendStrings.uiDialogsZhaReconfigureDeviceBatteryDeviceWarning
        strings.reconfigureRunInBackground = FrontendStrings.uiDialogsZhaReconfigureDeviceRunInBackground
        strings.reconfigureStartReconfiguration = FrontendStrings.uiDialogsZhaReconfigureDeviceStartReconfiguration
        strings.reconfigureInProgress = FrontendStrings.uiDialogsZhaReconfigureDeviceInProgress
        strings.reconfigureConfigurationFailed = FrontendStrings.uiDialogsZhaReconfigureDeviceConfigurationFailed
        strings.reconfigureConfigurationComplete = FrontendStrings.uiDialogsZhaReconfigureDeviceConfigurationComplete
        strings.reconfigureButtonShow = FrontendStrings.uiDialogsZhaReconfigureDeviceButtonShow
        strings.reconfigureButtonHide = FrontendStrings.uiDialogsZhaReconfigureDeviceButtonHide
        strings.reconfigureClusterHeader = FrontendStrings.uiDialogsZhaReconfigureDeviceClusterHeader
        strings.reconfigureBindHeader = FrontendStrings.uiDialogsZhaReconfigureDeviceBindHeader
        strings.reconfigureReportingHeader = FrontendStrings.uiDialogsZhaReconfigureDeviceReportingHeader
        strings.reconfigureAttribute = FrontendStrings.uiDialogsZhaReconfigureDeviceAttribute
        strings.reconfigureMinMaxChange = FrontendStrings.uiDialogsZhaReconfigureDeviceMinMaxChange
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
