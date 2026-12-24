import Foundation
import HADashboardKit
@testable import HomeAssistant
@testable import Shared
import Testing

/// The Zigbee panel's words in the app's language: in English each is
/// the kit's own, whatever it names or counts, so nothing the pages say changes with the
/// translation's wiring.
///
/// Generated with the translation (`integrations-gen/gen.py`) from the kit's declarations.
@MainActor
struct DashboardZHAStringsAppTests {
    private static let app = DashboardZHAStrings.app
    private static let kit = DashboardZHAStrings()

    // The words are read through key paths: the struct is large, and a test that copied it for
    // every word would need more stack than a test's thread has.
    private func same(_ word: KeyPath<DashboardZHAStrings, String>, _ name: String) {
        #expect(Self.app[keyPath: word] == Self.kit[keyPath: word], "\(name)")
    }

    private func same<Value>(
        _ word: KeyPath<DashboardZHAStrings, (Value) -> String>,
        _ value: Value,
        _ name: String
    ) {
        #expect(Self.app[keyPath: word](value) == Self.kit[keyPath: word](value), "\(name) of \(value)")
    }

    private func same<First, Second>(
        _ word: KeyPath<DashboardZHAStrings, (First, Second) -> String>,
        _ first: First,
        _ second: Second,
        _ name: String
    ) {
        let app = Self.app[keyPath: word](first, second)
        #expect(app == Self.kit[keyPath: word](first, second), "\(name) of \(first), \(second)")
    }

    private func same<First, Second, Third>(
        _ word: KeyPath<DashboardZHAStrings, (First, Second, Third) -> String>,
        _ values: (First, Second, Third),
        _ name: String
    ) {
        let app = Self.app[keyPath: word](values.0, values.1, values.2)
        #expect(app == Self.kit[keyPath: word](values.0, values.1, values.2), "\(name) of \(values)")
    }

    @Test func theWordsAreTheKitsInEnglish1() {
        same(\.commonClusters, "commonClusters")
        same(\.commonManufacturerCodeOverride, "commonManufacturerCodeOverride")
        same(\.commonValue, "commonValue")
        same(\.configurationPageStatusTitle, "configurationPageStatusTitle")
        same(\.configurationPageStatusOnline, "configurationPageStatusOnline")
        same(\.configurationPageStatusOffline, "configurationPageStatusOffline")
        same(\.configurationPageDevices, 0, "configurationPageDevices")
        same(\.configurationPageDevices, 1, "configurationPageDevices")
        same(\.configurationPageDevices, 2, "configurationPageDevices")
        same(\.configurationPageDevices, 7, "configurationPageDevices")
        same(\.configurationPageDevicesOffline, 0, "configurationPageDevicesOffline")
        same(\.configurationPageDevicesOffline, 1, "configurationPageDevicesOffline")
        same(\.configurationPageDevicesOffline, 2, "configurationPageDevicesOffline")
        same(\.configurationPageDevicesOffline, 7, "configurationPageDevicesOffline")
        same(\.configurationPageDeviceCount, 0, "configurationPageDeviceCount")
        same(\.configurationPageDeviceCount, 1, "configurationPageDeviceCount")
        same(\.configurationPageDeviceCount, 2, "configurationPageDeviceCount")
        same(\.configurationPageDeviceCount, 7, "configurationPageDeviceCount")
        same(\.configurationPageEntityCount, 0, "configurationPageEntityCount")
        same(\.configurationPageEntityCount, 1, "configurationPageEntityCount")
        same(\.configurationPageEntityCount, 2, "configurationPageEntityCount")
        same(\.configurationPageEntityCount, 7, "configurationPageEntityCount")
        same(\.configurationPageGroupCount, 0, "configurationPageGroupCount")
        same(\.configurationPageGroupCount, 1, "configurationPageGroupCount")
        same(\.configurationPageGroupCount, 2, "configurationPageGroupCount")
        same(\.configurationPageGroupCount, 7, "configurationPageGroupCount")
        same(\.configurationPageShowMap, "configurationPageShowMap")
        same(\.configurationPageUpdateButton, "configurationPageUpdateButton")
        same(\.configurationPageDownloadBackup, "configurationPageDownloadBackup")
        same(\.configurationPageDownloadBackupDescription, "configurationPageDownloadBackupDescription")
        same(\.configurationPageDownloadBackupAction, "configurationPageDownloadBackupAction")
        same(\.configurationPageBackupFailed, "configurationPageBackupFailed")
        same(\.configurationPageBackupIncompleteTitle, "configurationPageBackupIncompleteTitle")
        same(\.configurationPageBackupIncompleteText, "configurationPageBackupIncompleteText")
        same(\.configurationPageMigrateRadio, "configurationPageMigrateRadio")
        same(\.configurationPageMigrateRadioDescription, "configurationPageMigrateRadioDescription")
        same(\.configurationPageMigrateRadioAction, "configurationPageMigrateRadioAction")
        same(\.configurationPageGroupMembersAssumeStateLabel, "configurationPageGroupMembersAssumeStateLabel")
        same(\.configurationPageEnableIdentifyOnJoinLabel, "configurationPageEnableIdentifyOnJoinLabel")
        same(\.configurationPageDefaultLightTransitionLabel, "configurationPageDefaultLightTransitionLabel")
        same(\.configurationPageEnhancedLightTransitionLabel, "configurationPageEnhancedLightTransitionLabel")
        same(\.configurationPageLightTransitioningFlagLabel, "configurationPageLightTransitioningFlagLabel")
        same(\.configurationPageConsiderUnavailableMainsLabel, "configurationPageConsiderUnavailableMainsLabel")
        same(\.configurationPageConsiderUnavailableBatteryLabel, "configurationPageConsiderUnavailableBatteryLabel")
        same(\.configurationPageEnableMainsStartupPollingLabel, "configurationPageEnableMainsStartupPollingLabel")
    }

    @Test func theWordsAreTheKitsInEnglish2() {
        same(\.configurationPageMyNetworkTitle, "configurationPageMyNetworkTitle")
        same(\.configurationPageOptionsTitle, "configurationPageOptionsTitle")
        same(\.configurationPageOptionsDescription, "configurationPageOptionsDescription")
        same(\.configurationPageNetworkInfoTitle, "configurationPageNetworkInfoTitle")
        same(\.configurationPageNetworkInfoDescription, "configurationPageNetworkInfoDescription")
        same(\.configurationPageNetworkHealthTitle, "configurationPageNetworkHealthTitle")
        same(\.configurationPageNetworkHealthDescription, "configurationPageNetworkHealthDescription")
        same(\.configurationPageNetworkHealthAttention, 0, "configurationPageNetworkHealthAttention")
        same(\.configurationPageNetworkHealthAttention, 1, "configurationPageNetworkHealthAttention")
        same(\.configurationPageNetworkHealthAttention, 2, "configurationPageNetworkHealthAttention")
        same(\.configurationPageNetworkHealthAttention, 7, "configurationPageNetworkHealthAttention")
        same(\.configurationPageBackupRestoreTitle, "configurationPageBackupRestoreTitle")
        same(\.configurationPageBackupRestoreDescriptionShort, "configurationPageBackupRestoreDescriptionShort")
        same(\.configurationPageBackupRestoreDescription, "configurationPageBackupRestoreDescription")
        same(
            \.configurationPageGroupMembersAssumeStateDescription,
            "configurationPageGroupMembersAssumeStateDescription"
        )
        same(\.configurationPageEnableIdentifyOnJoinDescription, "configurationPageEnableIdentifyOnJoinDescription")
        same(\.configurationPageChannelDescription, "configurationPageChannelDescription")
        same(\.configurationPageDefaultLightTransitionDescription, "configurationPageDefaultLightTransitionDescription")
        same(
            \.configurationPageEnhancedLightTransitionDescription,
            "configurationPageEnhancedLightTransitionDescription"
        )
        same(\.configurationPageLightTransitioningFlagDescription, "configurationPageLightTransitioningFlagDescription")
        same(
            \.configurationPageConsiderUnavailableMainsDescription,
            "configurationPageConsiderUnavailableMainsDescription"
        )
        same(
            \.configurationPageConsiderUnavailableBatteryDescription,
            "configurationPageConsiderUnavailableBatteryDescription"
        )
        same(
            \.configurationPageEnableMainsStartupPollingDescription,
            "configurationPageEnableMainsStartupPollingDescription"
        )
        same(\.configurationPageChannelLabel, "configurationPageChannelLabel")
        same(\.configurationPageRadioType, "configurationPageRadioType")
        same(\.configurationPageSerialPort, "configurationPageSerialPort")
        same(\.configurationPageBaudrate, "configurationPageBaudrate")
        same(\.configurationPageCustomSeconds, "configurationPageCustomSeconds")
        same(\.configurationPageTimeout30Min, "Alpha", "configurationPageTimeout30Min")
        same(\.configurationPageTimeout1Hour, "Alpha", "configurationPageTimeout1Hour")
        same(\.configurationPageTimeout2Hours, "Alpha", "configurationPageTimeout2Hours")
        same(\.configurationPageTimeout6Hours, "Alpha", "configurationPageTimeout6Hours")
        same(\.configurationPageTimeout12Hours, "Alpha", "configurationPageTimeout12Hours")
        same(\.configurationPageTimeout24Hours, "Alpha", "configurationPageTimeout24Hours")
        same(\.configurationPageTimeoutDefault, "configurationPageTimeoutDefault")
        same(\.configurationPageTimeoutCustom, "configurationPageTimeoutCustom")
        same(\.configurationPageChangeChannel, "configurationPageChangeChannel")
        same(\.configurationPageChannelDialogTitle, "configurationPageChannelDialogTitle")
        same(\.configurationPageChannelDialogText, "configurationPageChannelDialogText")
        same(\.networkHealthTitle, "networkHealthTitle")
        same(\.networkHealthLoadingError, "networkHealthLoadingError")
        same(\.networkHealthNetworkTitle, "networkHealthNetworkTitle")
        same(\.networkHealthSnapshot, "networkHealthSnapshot")
        same(\.networkHealthSignalStrong, 0, "networkHealthSignalStrong")
        same(\.networkHealthSignalStrong, 1, "networkHealthSignalStrong")
    }

    @Test func theWordsAreTheKitsInEnglish3() {
        same(\.networkHealthSignalStrong, 2, "networkHealthSignalStrong")
        same(\.networkHealthSignalStrong, 7, "networkHealthSignalStrong")
        same(\.networkHealthSignalFair, 0, "networkHealthSignalFair")
        same(\.networkHealthSignalFair, 1, "networkHealthSignalFair")
        same(\.networkHealthSignalFair, 2, "networkHealthSignalFair")
        same(\.networkHealthSignalFair, 7, "networkHealthSignalFair")
        same(\.networkHealthSignalWeak, 0, "networkHealthSignalWeak")
        same(\.networkHealthSignalWeak, 1, "networkHealthSignalWeak")
        same(\.networkHealthSignalWeak, 2, "networkHealthSignalWeak")
        same(\.networkHealthSignalWeak, 7, "networkHealthSignalWeak")
        same(\.networkHealthSignalOffline, 0, "networkHealthSignalOffline")
        same(\.networkHealthSignalOffline, 1, "networkHealthSignalOffline")
        same(\.networkHealthSignalOffline, 2, "networkHealthSignalOffline")
        same(\.networkHealthSignalOffline, 7, "networkHealthSignalOffline")
        same(\.networkHealthUpdated, "Alpha", "networkHealthUpdated")
        same(\.networkHealthLqiValue, "Alpha", "networkHealthLqiValue")
        same(\.networkHealthAttentionTitle, 0, "networkHealthAttentionTitle")
        same(\.networkHealthAttentionTitle, 1, "networkHealthAttentionTitle")
        same(\.networkHealthAttentionTitle, 2, "networkHealthAttentionTitle")
        same(\.networkHealthAttentionTitle, 7, "networkHealthAttentionTitle")
        same(\.networkHealthWorthALook, "networkHealthWorthALook")
        same(\.networkHealthNoDevices, "networkHealthNoDevices")
        same(\.networkHealthViaRouter, "Alpha", "networkHealthViaRouter")
        same(\.networkHealthLastSeen, "Alpha", "networkHealthLastSeen")
        same(\.networkHealthJoined, "Alpha", "networkHealthJoined")
        same(\.networkHealthPowerMains, "networkHealthPowerMains")
        same(\.networkHealthPowerBattery, "networkHealthPowerBattery")
        same(\.networkHealthOffline, "networkHealthOffline")
        same(\.networkHealthSetupUnfinished, "networkHealthSetupUnfinished")
        same(\.networkHealthWeakSignal, "networkHealthWeakSignal")
        same(\.networkHealthWeakSignalCount, 0, "networkHealthWeakSignalCount")
        same(\.networkHealthWeakSignalCount, 1, "networkHealthWeakSignalCount")
        same(\.networkHealthWeakSignalCount, 2, "networkHealthWeakSignalCount")
        same(\.networkHealthWeakSignalCount, 7, "networkHealthWeakSignalCount")
        same(\.networkHealthWeakSignalAdvice, "networkHealthWeakSignalAdvice")
        same(\.networkHealthWeakSignalTip, "networkHealthWeakSignalTip")
        same(\.networkHealthLowBattery, "networkHealthLowBattery")
        same(\.networkHealthLowBatteryCount, 0, "networkHealthLowBatteryCount")
        same(\.networkHealthLowBatteryCount, 1, "networkHealthLowBatteryCount")
        same(\.networkHealthLowBatteryCount, 2, "networkHealthLowBatteryCount")
        same(\.networkHealthLowBatteryCount, 7, "networkHealthLowBatteryCount")
        same(\.networkHealthLowBatteryAdvice, "networkHealthLowBatteryAdvice")
        same(\.networkHealthLowBatteryTip, "networkHealthLowBatteryTip")
        same(\.networkHealthShowMap, "networkHealthShowMap")
        same(\.addDevicePageSpinner, "addDevicePageSpinner")
    }

    @Test func theWordsAreTheKitsInEnglish4() {
        same(\.addDevicePagePairingMode, "Alpha", "addDevicePagePairingMode")
        same(\.addDevicePagePairingModeLink, "addDevicePagePairingModeLink")
        same(\.addDevicePageDiscoveredText, "addDevicePageDiscoveredText")
        same(\.addDevicePageNoDevicesFound, "addDevicePageNoDevicesFound")
        same(\.addDevicePageSearchAgain, "addDevicePageSearchAgain")
        same(\.devicePageHeading, "devicePageHeading")
        same(\.devicePageInformation, "devicePageInformation")
        same(\.devicePageIeee, "devicePageIeee")
        same(\.devicePageNwk, "devicePageNwk")
        same(\.devicePageSrcId, "devicePageSrcId")
        same(\.devicePageBindingsError, "devicePageBindingsError")
        same(\.devicePageNoBindings, "devicePageNoBindings")
        same(\.devicePageNotFound, "devicePageNotFound")
        same(\.devicePageTabsClusters, "devicePageTabsClusters")
        same(\.devicePageTabsBindings, "devicePageTabsBindings")
        same(\.devicePageTabsSignature, "devicePageTabsSignature")
        same(\.devicePageTabsNeighbors, "devicePageTabsNeighbors")
        same(\.devicePageTabDescriptionsSignature, "devicePageTabDescriptionsSignature")
        same(\.devicePageTabDescriptionsNeighbors, "devicePageTabDescriptionsNeighbors")
        same(\.addDevice, "addDevice")
        same(\.clustersHeader, "clustersHeader")
        same(\.clustersChangeCluster, "clustersChangeCluster")
        same(\.clustersClusterDescription, ("Alpha", "Beta", "Gamma"), "clustersClusterDescription")
        same(\.clustersLoadFailed, "clustersLoadFailed")
        same(\.clustersNoClusters, "clustersNoClusters")
        same(\.clustersTabsAttributes, "clustersTabsAttributes")
        same(\.clustersTabsCommands, "clustersTabsCommands")
        same(\.clusterAttributesHeader, "clusterAttributesHeader")
        same(\.clusterAttributesIntroduction, "clusterAttributesIntroduction")
        same(\.clusterAttributesAttributesOfCluster, "clusterAttributesAttributesOfCluster")
        same(\.clusterAttributesReadZigbeeAttribute, "clusterAttributesReadZigbeeAttribute")
        same(\.clusterAttributesWriteZigbeeAttribute, "clusterAttributesWriteZigbeeAttribute")
        same(\.clusterCommandsHeader, "clusterCommandsHeader")
        same(\.clusterCommandsIntroduction, "clusterCommandsIntroduction")
        same(\.clusterCommandsCommandsOfCluster, "clusterCommandsCommandsOfCluster")
        same(\.clusterCommandsIssueZigbeeCommand, "clusterCommandsIssueZigbeeCommand")
        same(\.clusterCommandsHelpCommandDropdown, "clusterCommandsHelpCommandDropdown")
        same(\.devicePairingCardPaired, "devicePairingCardPaired")
        same(\.devicePairingCardPairedStatusText, "devicePairingCardPairedStatusText")
        same(\.devicePairingCardInterviewComplete, "devicePairingCardInterviewComplete")
        same(\.devicePairingCardInterviewCompleteStatusText, "devicePairingCardInterviewCompleteStatusText")
        same(\.devicePairingCardConfigured, "devicePairingCardConfigured")
        same(\.devicePairingCardConfiguredStatusText, "devicePairingCardConfiguredStatusText")
        same(\.devicePairingCardInitialized, "devicePairingCardInitialized")
        same(\.devicePairingCardInitializedStatusText, "devicePairingCardInitializedStatusText")
    }

    @Test func theWordsAreTheKitsInEnglish5() {
        same(\.networkCaption, "networkCaption")
        same(\.groupsAddGroup, "groupsAddGroup")
        same(\.groupsCaption, "groupsCaption")
        same(\.groupsGroups, "groupsGroups")
        same(\.groupsGroupId, "groupsGroupId")
        same(\.groupsMembers, "groupsMembers")
        same(\.groupsGroupInfo, "groupsGroupInfo")
        same(\.groupsGroupDetails, "groupsGroupDetails")
        same(\.groupsGroupNotFound, "groupsGroupNotFound")
        same(\.groupsAddMembers, "groupsAddMembers")
        same(\.groupsRemoveMembers, "groupsRemoveMembers")
        same(\.groupsRemovingMembers, "groupsRemovingMembers")
        same(\.groupsNoMembers, "groupsNoMembers")
        same(\.groupsNoDevicesFound, "groupsNoDevicesFound")
        same(\.groupsNoDevicesToAdd, "groupsNoDevicesToAdd")
        same(\.groupsNoEntities, "groupsNoEntities")
        same(\.groupsEntityCount, 0, "groupsEntityCount")
        same(\.groupsEntityCount, 1, "groupsEntityCount")
        same(\.groupsEntityCount, 2, "groupsEntityCount")
        same(\.groupsEntityCount, 7, "groupsEntityCount")
        same(\.groupsEntityCountPlural, 0, "groupsEntityCountPlural")
        same(\.groupsEntityCountPlural, 1, "groupsEntityCountPlural")
        same(\.groupsEntityCountPlural, 2, "groupsEntityCountPlural")
        same(\.groupsEntityCountPlural, 7, "groupsEntityCountPlural")
        same(\.groupsOpenDevice, "groupsOpenDevice")
        same(\.groupsCreateGroupDetails, "groupsCreateGroupDetails")
        same(\.groupsGroupNamePlaceholder, "groupsGroupNamePlaceholder")
        same(\.groupsGroupIdPlaceholder, "groupsGroupIdPlaceholder")
        same(\.groupsCreateGroup, "groupsCreateGroup")
        same(\.groupsCreate, "groupsCreate")
        same(\.groupsCreatingGroup, "groupsCreatingGroup")
        same(\.groupsDelete, "groupsDelete")
        same(\.groupsEndpoint, "groupsEndpoint")
        same(\.groupsAssociatedEntities, "groupsAssociatedEntities")
        same(\.groupsNoAssociatedEntities, "groupsNoAssociatedEntities")
        same(\.groupsLoadFailed, "groupsLoadFailed")
        same(\.visualizationHeader, "visualizationHeader")
        same(\.visualizationCaption, "visualizationCaption")
        same(\.visualizationRefreshTopology, "visualizationRefreshTopology")
        same(\.visualizationDevice, "visualizationDevice")
        same(\.visualizationDeviceType, "visualizationDeviceType")
        same(\.visualizationDeviceNotInDb, "visualizationDeviceNotInDb")
        same(\.visualizationArea, "visualizationArea")
        same(\.visualizationCoordinator, "visualizationCoordinator")
        same(\.visualizationRouter, "visualizationRouter")
    }

    @Test func theWordsAreTheKitsInEnglish6() {
        same(\.visualizationEndDevice, "visualizationEndDevice")
        same(\.visualizationGreenPower, "visualizationGreenPower")
        same(\.visualizationOffline, "visualizationOffline")
        same(\.visualizationUnknownParent, "visualizationUnknownParent")
        same(\.deviceBindingHeader, "deviceBindingHeader")
        same(\.deviceBindingIntroduction, "deviceBindingIntroduction")
        same(\.deviceBindingBind, "deviceBindingBind")
        same(\.deviceBindingUnbind, "deviceBindingUnbind")
        same(\.deviceBindingPickerLabel, "deviceBindingPickerLabel")
        same(\.groupBindingHeader, "groupBindingHeader")
        same(\.groupBindingIntroduction, "groupBindingIntroduction")
        same(\.groupBindingGroupPickerLabel, "groupBindingGroupPickerLabel")
        same(\.groupBindingGroupPickerHelp, "groupBindingGroupPickerHelp")
        same(\.groupBindingClusterSelectionHelp, "groupBindingClusterSelectionHelp")
        same(\.groupBindingBindButtonLabel, "groupBindingBindButtonLabel")
        same(\.groupBindingUnbindButtonLabel, "groupBindingUnbindButtonLabel")
        same(\.groupBindingBindButtonHelp, "groupBindingBindButtonHelp")
        same(\.groupBindingUnbindButtonHelp, "groupBindingUnbindButtonHelp")
        same(\.neighborsName, "neighborsName")
        same(\.neighborsLqi, "neighborsLqi")
        same(\.neighborsRelationship, "neighborsRelationship")
        same(\.neighborsDepth, "neighborsDepth")
        same(\.neighborsLoadFailed, "neighborsLoadFailed")
        same(\.neighborsNoNeighbors, "neighborsNoNeighbors")
        same(\.changeChannelDialogTitle, "changeChannelDialogTitle")
        same(\.changeChannelDialogNewChannel, "changeChannelDialogNewChannel")
        same(\.changeChannelDialogChangeChannel, "changeChannelDialogChangeChannel")
        same(\.changeChannelDialogMigrationWarningTitle, "changeChannelDialogMigrationWarningTitle")
        same(\.changeChannelDialogMigrationWarning, "changeChannelDialogMigrationWarning")
        same(\.changeChannelDialogDescription, "changeChannelDialogDescription")
        same(\.changeChannelDialogSmartExplanation, "changeChannelDialogSmartExplanation")
        same(\.changeChannelDialogChannelHasBeenChanged, "changeChannelDialogChannelHasBeenChanged")
        same(\.changeChannelDialogDevicesWillRejoin, "changeChannelDialogDevicesWillRejoin")
        same(\.changeChannelDialogChannelAuto, "changeChannelDialogChannelAuto")
        same(\.deviceInfoManuf, "Alpha", "deviceInfoManuf")
        same(\.deviceInfoNoArea, "deviceInfoNoArea")
        same(\.deviceInfoDeviceSignature, "deviceInfoDeviceSignature")
        same(\.deviceInfoDeviceChildren, "deviceInfoDeviceChildren")
        same(\.deviceInfoButtonsAdd, "deviceInfoButtonsAdd")
        same(\.deviceInfoButtonsRemove, "deviceInfoButtonsRemove")
        same(\.deviceInfoButtonsManage, "deviceInfoButtonsManage")
        same(\.deviceInfoButtonsReconfigure, "deviceInfoButtonsReconfigure")
        same(\.deviceInfoButtonsViewNetwork, "deviceInfoButtonsViewNetwork")
        same(\.deviceInfoServicesReconfigure, "deviceInfoServicesReconfigure")
        same(\.deviceInfoServicesUpdateDeviceName, "deviceInfoServicesUpdateDeviceName")
    }

    @Test func theWordsAreTheKitsInEnglish7() {
        same(\.deviceInfoServicesRemove, "deviceInfoServicesRemove")
        same(\.deviceInfoServicesZigbeeInformation, "deviceInfoServicesZigbeeInformation")
        same(\.deviceInfoConfirmationsRemoveTitle, "deviceInfoConfirmationsRemoveTitle")
        same(\.deviceInfoConfirmationsRemoveText, "deviceInfoConfirmationsRemoveText")
        same(\.deviceInfoQuirk, "deviceInfoQuirk")
        same(\.deviceInfoLastSeen, "deviceInfoLastSeen")
        same(\.deviceInfoPowerSource, "deviceInfoPowerSource")
        same(\.deviceInfoUnknown, "deviceInfoUnknown")
        same(\.deviceInfoZhaDeviceCardDeviceNamePlaceholder, "deviceInfoZhaDeviceCardDeviceNamePlaceholder")
        same(\.reconfigureHeading, "reconfigureHeading")
        same(\.reconfigureConfiguringAlt, "reconfigureConfiguringAlt")
        same(\.reconfigureIntroduction, "reconfigureIntroduction")
        same(\.reconfigureBatteryDeviceWarning, "reconfigureBatteryDeviceWarning")
        same(\.reconfigureRunInBackground, "reconfigureRunInBackground")
        same(\.reconfigureStartReconfiguration, "reconfigureStartReconfiguration")
        same(\.reconfigureInProgress, "reconfigureInProgress")
        same(\.reconfigureConfigurationFailed, "reconfigureConfigurationFailed")
        same(\.reconfigureConfigurationComplete, "reconfigureConfigurationComplete")
        same(\.reconfigureButtonShow, "reconfigureButtonShow")
        same(\.reconfigureButtonHide, "reconfigureButtonHide")
        same(\.reconfigureClusterHeader, "reconfigureClusterHeader")
        same(\.reconfigureBindHeader, "reconfigureBindHeader")
        same(\.reconfigureReportingHeader, "reconfigureReportingHeader")
        same(\.reconfigureAttribute, "reconfigureAttribute")
        same(\.reconfigureMinMaxChange, "reconfigureMinMaxChange")
        same(\.entryStateLoaded, "entryStateLoaded")
        same(\.entryStateSetupError, "entryStateSetupError")
        same(\.entryStateMigrationError, "entryStateMigrationError")
        same(\.entryStateSetupRetry, "entryStateSetupRetry")
        same(\.entryStateNotLoaded, "entryStateNotLoaded")
        same(\.entryStateFailedUnload, "entryStateFailedUnload")
        same(\.entryStateSetupInProgress, "entryStateSetupInProgress")
        same(\.entryStateUnloadInProgress, "entryStateUnloadInProgress")
    }
}
