import HADashboardPanelsKit
import Shared

extension DashboardMatterStrings {
    /// The Matter panel's words in the user's language, from the app's translations.
    static var app: DashboardMatterStrings {
        var strings = DashboardMatterStrings()
        strings.panelThreadPanel = FrontendStrings.uiPanelConfigMatterPanelThreadPanel
        strings.panelThreadPanelDescription = FrontendStrings.uiPanelConfigMatterPanelThreadPanelDescription
        strings.panelAddDevice = FrontendStrings.uiPanelConfigMatterPanelAddDevice
        strings.panelStatusOnline = FrontendStrings.uiPanelConfigMatterPanelStatusOnline
        strings.panelStatusOffline = FrontendStrings.uiPanelConfigMatterPanelStatusOffline
        strings.panelDevicesOffline = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigMatterPanelDevicesOffline,
            ["count": $0]
        ) }
        strings.panelMyNetworkTitle = FrontendStrings.uiPanelConfigMatterPanelMyNetworkTitle
        strings.panelShowMap = FrontendStrings.uiPanelConfigBluetoothShowMap
        strings
            .panelDevices = { FrontendStrings.format(FrontendStrings.uiPanelConfigMatterPanelDevices, ["count": $0]) }
        strings.panelDeviceCount = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigMatterPanelDeviceCount,
            ["count": $0]
        ) }
        strings.panelEntityCount = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigMatterPanelEntityCount,
            ["count": $0]
        ) }
        strings.panelOptionsTitle = FrontendStrings.uiPanelConfigMatterPanelOptionsTitle
        strings.panelOptionsDescription = FrontendStrings.uiPanelConfigMatterPanelOptionsDescription
        strings.panelMobileAppCommisioning = FrontendStrings.uiPanelConfigMatterPanelMobileAppCommisioning
        strings.panelMobileAppCommisioningDescription = FrontendStrings
            .uiPanelConfigMatterPanelMobileAppCommisioningDescription
        strings.panelMobileAppCommisioningAction = FrontendStrings.uiPanelConfigMatterPanelMobileAppCommisioningAction
        strings.panelCommissionDevice = FrontendStrings.uiPanelConfigMatterPanelCommissionDevice
        strings.panelCommissionDeviceDescription = FrontendStrings.uiPanelConfigMatterPanelCommissionDeviceDescription
        strings.panelCommissionDeviceAction = FrontendStrings.uiPanelConfigMatterPanelCommissionDeviceAction
        strings.panelAddSharedDevice = FrontendStrings.uiPanelConfigMatterPanelAddSharedDevice
        strings.panelAddSharedDeviceDescription = FrontendStrings.uiPanelConfigMatterPanelAddSharedDeviceDescription
        strings.panelAddSharedDeviceAction = FrontendStrings.uiPanelConfigMatterPanelAddSharedDeviceAction
        strings.panelSetWifiCredentials = FrontendStrings.uiPanelConfigMatterPanelSetWifiCredentials
        strings.panelSetWifiCredentialsDescription = FrontendStrings
            .uiPanelConfigMatterPanelSetWifiCredentialsDescription
        strings.panelSetWifiCredentialsAction = FrontendStrings.uiPanelConfigMatterPanelSetWifiCredentialsAction
        strings.panelSetThreadCredentials = FrontendStrings.uiPanelConfigMatterPanelSetThreadCredentials
        strings.panelSetThreadCredentialsDescription = FrontendStrings
            .uiPanelConfigMatterPanelSetThreadCredentialsDescription
        strings.panelSetThreadCredentialsAction = FrontendStrings.uiPanelConfigMatterPanelSetThreadCredentialsAction
        strings.panelPromptsNetworkNameTitle = FrontendStrings.uiPanelConfigMatterPanelPromptsNetworkNameTitle
        strings.panelPromptsNetworkNameInputLabel = FrontendStrings.uiPanelConfigMatterPanelPromptsNetworkNameInputLabel
        strings.panelPromptsNetworkNameConfirm = FrontendStrings.uiPanelConfigMatterPanelPromptsNetworkNameConfirm
        strings.panelPromptsPasscodeTitle = FrontendStrings.uiPanelConfigMatterPanelPromptsPasscodeTitle
        strings.panelPromptsPasscodeInputLabel = FrontendStrings.uiPanelConfigMatterPanelPromptsPasscodeInputLabel
        strings.panelPromptsPasscodeConfirm = FrontendStrings.uiPanelConfigMatterPanelPromptsPasscodeConfirm
        strings.panelPromptsCommissionDeviceTitle = FrontendStrings.uiPanelConfigMatterPanelPromptsCommissionDeviceTitle
        strings.panelPromptsCommissionDeviceInputLabel = FrontendStrings
            .uiPanelConfigMatterPanelPromptsCommissionDeviceInputLabel
        strings.panelPromptsCommissionDeviceConfirm = FrontendStrings
            .uiPanelConfigMatterPanelPromptsCommissionDeviceConfirm
        strings.panelPromptsAddSharedDeviceTitle = FrontendStrings.uiPanelConfigMatterPanelPromptsAddSharedDeviceTitle
        strings.panelPromptsAddSharedDeviceInputLabel = FrontendStrings
            .uiPanelConfigMatterPanelPromptsAddSharedDeviceInputLabel
        strings.panelPromptsAddSharedDeviceConfirm = FrontendStrings
            .uiPanelConfigMatterPanelPromptsAddSharedDeviceConfirm
        strings.panelPromptsSetThreadTitle = FrontendStrings.uiPanelConfigMatterPanelPromptsSetThreadTitle
        strings.panelPromptsSetThreadInputLabel = FrontendStrings.uiPanelConfigMatterPanelPromptsSetThreadInputLabel
        strings.panelPromptsSetThreadConfirm = FrontendStrings.uiPanelConfigMatterPanelPromptsSetThreadConfirm
        strings.visualizationHeader = FrontendStrings.uiPanelConfigMatterVisualizationHeader
        strings.visualizationRefreshTopology = FrontendStrings.uiPanelConfigMatterVisualizationRefreshTopology
        strings.visualizationBorderRouter = FrontendStrings.uiPanelConfigMatterVisualizationBorderRouter
        strings.visualizationRouter = FrontendStrings.uiPanelConfigMatterVisualizationRouter
        strings.visualizationEndDevice = FrontendStrings.uiPanelConfigMatterVisualizationEndDevice
        strings.visualizationWifiAp = FrontendStrings.uiPanelConfigMatterVisualizationWifiAp
        strings.visualizationOffline = FrontendStrings.uiPanelConfigMatterVisualizationOffline
        strings.visualizationOnline = FrontendStrings.uiPanelConfigMatterVisualizationOnline
        strings.visualizationUnknownDevice = FrontendStrings.uiPanelConfigMatterVisualizationUnknownDevice
        strings.visualizationUnknownDevices = FrontendStrings.uiPanelConfigMatterVisualizationUnknownDevices
        strings.visualizationBridged = FrontendStrings.uiPanelConfigMatterVisualizationBridged
        strings.visualizationBridgedDevice = FrontendStrings.uiPanelConfigMatterVisualizationBridgedDevice
        strings.visualizationBridgedDevices = FrontendStrings.uiPanelConfigMatterVisualizationBridgedDevices
        strings.visualizationShowBridgedDevices = FrontendStrings.uiPanelConfigMatterVisualizationShowBridgedDevices
        strings.visualizationHideBridgedDevices = FrontendStrings.uiPanelConfigMatterVisualizationHideBridgedDevices
        strings.visualizationBridgedBy = FrontendStrings.uiPanelConfigIntegrationsConfigEntryVia
        strings.visualizationNode = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigMatterVisualizationNode,
            ["node_id": $0]
        ) }
        strings.visualizationNodeId = FrontendStrings.uiPanelConfigMatterVisualizationNodeId
        strings.visualizationNetwork = FrontendStrings.uiPanelConfigMatterVisualizationNetwork
        strings.visualizationRole = FrontendStrings.uiPanelConfigMatterVisualizationRole
        strings.visualizationStatus = FrontendStrings.uiPanelConfigMatterVisualizationStatus
        strings.visualizationManufacturer = FrontendStrings.uiPanelConfigMatterVisualizationManufacturer
        strings.visualizationModel = FrontendStrings.uiPanelConfigMatterVisualizationModel
        strings.visualizationArea = FrontendStrings.uiPanelConfigMatterVisualizationArea
        strings.visualizationLastSeen = FrontendStrings.uiPanelConfigMatterVisualizationLastSeen
        strings.visualizationViaRouteTable = FrontendStrings.uiPanelConfigMatterVisualizationViaRouteTable
        strings.visualizationEmpty = FrontendStrings.uiPanelConfigMatterVisualizationEmpty
        strings.visualizationNotSupported = FrontendStrings.uiPanelConfigMatterVisualizationNotSupported
        strings.visualizationErrorLoading = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigMatterVisualizationErrorLoading,
            ["error": $0]
        ) }
        strings.visualizationStrengthStrong = FrontendStrings.uiPanelConfigMatterVisualizationStrengthStrong
        strings.visualizationStrengthMedium = FrontendStrings.uiPanelConfigMatterVisualizationStrengthMedium
        strings.visualizationStrengthWeak = FrontendStrings.uiPanelConfigMatterVisualizationStrengthWeak
        strings.visualizationStrengthNone = FrontendStrings.uiPanelConfigMatterVisualizationStrengthNone
        strings.visualizationStrengthUnknown = FrontendStrings.uiPanelConfigMatterVisualizationStrengthUnknown
        strings.visualizationRolesLeader = FrontendStrings.uiPanelConfigMatterVisualizationRolesLeader
        strings.visualizationRolesRouter = FrontendStrings.uiPanelConfigMatterVisualizationRolesRouter
        strings.visualizationRolesReed = FrontendStrings.uiPanelConfigMatterVisualizationRolesReed
        strings.visualizationRolesEndDevice = FrontendStrings.uiPanelConfigMatterVisualizationRolesEndDevice
        strings.visualizationRolesSleepyEndDevice = FrontendStrings.uiPanelConfigMatterVisualizationRolesSleepyEndDevice
        strings.visualizationRolesUnassigned = FrontendStrings.uiPanelConfigMatterVisualizationRolesUnassigned
        strings.visualizationRolesStation = FrontendStrings.uiPanelConfigMatterVisualizationRolesStation
        strings.visualizationRolesAp = FrontendStrings.uiPanelConfigMatterVisualizationRolesAp
        strings.networkTypeThread = FrontendStrings.uiPanelConfigMatterNetworkTypeThread
        strings.networkTypeWifi = FrontendStrings.uiPanelConfigMatterNetworkTypeWifi
        strings.networkTypeEthernet = FrontendStrings.uiPanelConfigMatterNetworkTypeEthernet
        strings.networkTypeUnknown = FrontendStrings.uiPanelConfigMatterNetworkTypeUnknown
        strings.nodeTypeEndDevice = FrontendStrings.uiPanelConfigMatterNodeTypeEndDevice
        strings.nodeTypeSleepyEndDevice = FrontendStrings.uiPanelConfigMatterNodeTypeSleepyEndDevice
        strings.nodeTypeRoutingEndDevice = FrontendStrings.uiPanelConfigMatterNodeTypeRoutingEndDevice
        strings.nodeTypeBridge = FrontendStrings.uiPanelConfigMatterNodeTypeBridge
        strings.nodeTypeUnknown = FrontendStrings.uiPanelConfigMatterNodeTypeUnknown
        strings.deviceInfoMatterInfo = FrontendStrings.uiPanelConfigMatterDeviceInfoMatterInfo
        strings.deviceInfoNodeId = FrontendStrings.uiPanelConfigMatterDeviceInfoNodeId
        strings.deviceInfoNetworkType = FrontendStrings.uiPanelConfigMatterDeviceInfoNetworkType
        strings.deviceInfoNodeType = FrontendStrings.uiPanelConfigMatterDeviceInfoNodeType
        strings.deviceInfoNetworkName = FrontendStrings.uiPanelConfigMatterDeviceInfoNetworkName
        strings.deviceInfoIpAdresses = FrontendStrings.uiPanelConfigMatterDeviceInfoIpAdresses
        strings.deviceInfoMacAddress = FrontendStrings.uiPanelConfigMatterDeviceInfoMacAddress
        strings.deviceInfoAvailable = FrontendStrings.uiPanelConfigMatterDeviceInfoAvailable
        strings.deviceActionsReinterviewDevice = FrontendStrings.uiPanelConfigMatterDeviceActionsReinterviewDevice
        strings.deviceActionsPingDevice = FrontendStrings.uiPanelConfigMatterDeviceActionsPingDevice
        strings.deviceActionsOpenCommissioningWindow = FrontendStrings
            .uiPanelConfigMatterDeviceActionsOpenCommissioningWindow
        strings.deviceActionsManageFabrics = FrontendStrings.uiPanelConfigMatterDeviceActionsManageFabrics
        strings.deviceActionsManageLock = FrontendStrings.uiPanelConfigMatterDeviceActionsManageLock
        strings.deviceActionsViewThreadNetwork = FrontendStrings.uiPanelConfigMatterDeviceActionsViewThreadNetwork
        strings.manageFabricsTitle = FrontendStrings.uiPanelConfigMatterManageFabricsTitle
        strings.manageFabricsFabrics = FrontendStrings.uiPanelConfigMatterManageFabricsFabrics
        strings.manageFabricsRemoveFabricConfirmHeader = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigMatterManageFabricsRemoveFabricConfirmHeader,
            ["fabric": $0]
        ) }
        strings.manageFabricsRemoveFabricConfirmText = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigMatterManageFabricsRemoveFabricConfirmText,
            ["fabric": $0]
        ) }
        strings.manageFabricsRemoveFabricFailedHeader = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigMatterManageFabricsRemoveFabricFailedHeader,
            ["fabric": $0]
        ) }
        strings.manageFabricsRemoveFabricFailedText = FrontendStrings
            .uiPanelConfigMatterManageFabricsRemoveFabricFailedText
        strings.reinterviewNodeTitle = FrontendStrings.uiPanelConfigMatterReinterviewNodeTitle
        strings.reinterviewNodeIntroduction = FrontendStrings.uiPanelConfigMatterReinterviewNodeIntroduction
        strings.reinterviewNodeBatteryDeviceWarning = FrontendStrings
            .uiPanelConfigMatterReinterviewNodeBatteryDeviceWarning
        strings.reinterviewNodeRunInBackground = FrontendStrings.uiPanelConfigMatterReinterviewNodeRunInBackground
        strings.reinterviewNodeStartReinterview = FrontendStrings.uiPanelConfigMatterReinterviewNodeStartReinterview
        strings.reinterviewNodeInProgress = FrontendStrings.uiPanelConfigMatterReinterviewNodeInProgress
        strings.reinterviewNodeInterviewFailed = FrontendStrings.uiPanelConfigMatterReinterviewNodeInterviewFailed
        strings.reinterviewNodeInterviewComplete = FrontendStrings.uiPanelConfigMatterReinterviewNodeInterviewComplete
        strings.pingNodeTitle = FrontendStrings.uiPanelConfigMatterPingNodeTitle
        strings.pingNodeIntroduction = FrontendStrings.uiPanelConfigMatterPingNodeIntroduction
        strings.pingNodeBatteryDeviceWarning = FrontendStrings.uiPanelConfigMatterPingNodeBatteryDeviceWarning
        strings.pingNodeStartPing = FrontendStrings.uiPanelConfigMatterPingNodeStartPing
        strings.pingNodeInProgress = FrontendStrings.uiPanelConfigMatterPingNodeInProgress
        strings.pingNodePingFailed = FrontendStrings.uiPanelConfigMatterPingNodePingFailed
        strings.pingNodePingComplete = FrontendStrings.uiPanelConfigMatterPingNodePingComplete
        strings.pingNodeNoIpFound = FrontendStrings.uiPanelConfigMatterPingNodeNoIpFound
        strings.openCommissioningWindowTitle = FrontendStrings.uiPanelConfigMatterOpenCommissioningWindowTitle
        strings.openCommissioningWindowDescription = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigMatterOpenCommissioningWindowDescription,
            ["startCommissioning": $0]
        ) }
        strings.openCommissioningWindowPreventMisuseDescription = FrontendStrings
            .uiPanelConfigMatterOpenCommissioningWindowPreventMisuseDescription
        strings.openCommissioningWindowStartCommissioning = FrontendStrings
            .uiPanelConfigMatterOpenCommissioningWindowStartCommissioning
        strings.openCommissioningWindowInProgress = FrontendStrings.uiPanelConfigMatterOpenCommissioningWindowInProgress
        strings.openCommissioningWindowFailed = FrontendStrings.uiPanelConfigMatterOpenCommissioningWindowFailed
        strings.openCommissioningWindowSuccess = FrontendStrings.uiPanelConfigMatterOpenCommissioningWindowSuccess
        strings.openCommissioningWindowScanCode = FrontendStrings.uiPanelConfigMatterOpenCommissioningWindowScanCode
        strings.openCommissioningWindowScanCodeAddToAppleHome =
            { FrontendStrings.format(
                FrontendStrings.uiPanelConfigMatterOpenCommissioningWindowScanCodeAddToAppleHome,
                ["button": $0]
            ) }
        strings.openCommissioningWindowScanCodeShareWithApp = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigMatterOpenCommissioningWindowScanCodeShareWithApp,
            ["button": $0]
        ) }
        strings.openCommissioningWindowCopyCode = FrontendStrings.uiPanelConfigMatterOpenCommissioningWindowCopyCode
        strings.openCommissioningWindowAddToAppleHome = FrontendStrings
            .uiPanelConfigMatterOpenCommissioningWindowAddToAppleHome
        strings.openCommissioningWindowShareWithApp = FrontendStrings
            .uiPanelConfigMatterOpenCommissioningWindowShareWithApp
        strings.openCommissioningWindowShareFailed = FrontendStrings
            .uiPanelConfigMatterOpenCommissioningWindowShareFailed
        strings.openCommissioningWindowShareExpired = FrontendStrings
            .uiPanelConfigMatterOpenCommissioningWindowShareExpired
        strings.openCommissioningWindowNewCode = FrontendStrings.uiPanelConfigMatterOpenCommissioningWindowNewCode
        strings.lockManage = FrontendStrings.uiPanelConfigMatterLockManage
        strings.lockDialogTitle = FrontendStrings.uiPanelConfigMatterLockDialogTitle
        strings.lockUsersTitle = FrontendStrings.uiPanelConfigMatterLockUsersTitle
        strings.lockUsersAdd = FrontendStrings.uiPanelConfigMatterLockUsersAdd
        strings.lockUsersEdit = FrontendStrings.uiPanelConfigMatterLockUsersEdit
        strings.lockUsersDelete = FrontendStrings.uiPanelConfigMatterLockUsersDelete
        strings.lockUsersName = FrontendStrings.uiPanelConfigMatterLockUsersName
        strings.lockUsersStatus = FrontendStrings.uiPanelConfigMatterLockUsersStatus
        strings.lockUsersType = FrontendStrings.uiPanelConfigMatterLockUsersType
        strings.lockUsersCredentialRule = FrontendStrings.uiPanelConfigMatterLockUsersCredentialRule
        strings.lockUsersCredentials = FrontendStrings.uiPanelConfigMatterLockUsersCredentials
        strings.lockUsersNoUsers = FrontendStrings.uiPanelConfigMatterLockUsersNoUsers
        strings.lockUsersUserStatusAvailable = FrontendStrings.uiPanelConfigMatterLockUsersUserStatusAvailable
        strings.lockUsersUserStatusOccupiedEnabled = FrontendStrings
            .uiPanelConfigMatterLockUsersUserStatusOccupiedEnabled
        strings.lockUsersUserStatusOccupiedDisabled = FrontendStrings
            .uiPanelConfigMatterLockUsersUserStatusOccupiedDisabled
        strings.lockUsersUserTypeUnrestrictedUser = FrontendStrings.uiPanelConfigMatterLockUsersUserTypeUnrestrictedUser
        strings.lockUsersUserTypeYearDayScheduleUser = FrontendStrings
            .uiPanelConfigMatterLockUsersUserTypeYearDayScheduleUser
        strings.lockUsersUserTypeWeekDayScheduleUser = FrontendStrings
            .uiPanelConfigMatterLockUsersUserTypeWeekDayScheduleUser
        strings.lockUsersUserTypeProgrammingUser = FrontendStrings.uiPanelConfigMatterLockUsersUserTypeProgrammingUser
        strings.lockUsersUserTypeNonAccessUser = FrontendStrings.uiPanelConfigMatterLockUsersUserTypeNonAccessUser
        strings.lockUsersUserTypeForcedUser = FrontendStrings.uiPanelConfigMatterLockUsersUserTypeForcedUser
        strings.lockUsersUserTypeDisposableUser = FrontendStrings.uiPanelConfigMatterLockUsersUserTypeDisposableUser
        strings.lockUsersUserTypeExpiringUser = FrontendStrings.uiPanelConfigMatterLockUsersUserTypeExpiringUser
        strings.lockUsersUserTypeScheduleRestrictedUser = FrontendStrings
            .uiPanelConfigMatterLockUsersUserTypeScheduleRestrictedUser
        strings.lockUsersUserTypeRemoteOnlyUser = FrontendStrings.uiPanelConfigMatterLockUsersUserTypeRemoteOnlyUser
        strings.lockUsersCredentialRulesSingle = FrontendStrings.uiPanelConfigMatterLockUsersCredentialRulesSingle
        strings.lockUsersCredentialRulesDual = FrontendStrings.uiPanelConfigMatterLockUsersCredentialRulesDual
        strings.lockUsersCredentialRulesTri = FrontendStrings.uiPanelConfigMatterLockUsersCredentialRulesTri
        strings.lockUsersUserTypesUnrestrictedUserLabel = FrontendStrings
            .uiPanelConfigMatterLockUsersUserTypesUnrestrictedUserLabel
        strings.lockUsersUserTypesUnrestrictedUserDescription = FrontendStrings
            .uiPanelConfigMatterLockUsersUserTypesUnrestrictedUserDescription
        strings.lockUsersUserTypesDisposableUserLabel = FrontendStrings
            .uiPanelConfigMatterLockUsersUserTypesDisposableUserLabel
        strings.lockUsersUserTypesDisposableUserDescription = FrontendStrings
            .uiPanelConfigMatterLockUsersUserTypesDisposableUserDescription
        strings.lockCredentialsAdd = FrontendStrings.uiPanelConfigMatterLockCredentialsAdd
        strings.lockCredentialsEdit = FrontendStrings.uiPanelConfigMatterLockCredentialsEdit
        strings.lockCredentialsDelete = FrontendStrings.uiPanelConfigMatterLockCredentialsDelete
        strings.lockCredentialsType = FrontendStrings.uiPanelConfigMatterLockCredentialsType
        strings.lockCredentialsData = FrontendStrings.uiPanelConfigMatterLockCredentialsData
        strings.lockCredentialsPin = FrontendStrings.uiPanelConfigMatterLockCredentialsPin
        strings.lockCredentialsTypesPin = FrontendStrings.uiPanelConfigMatterLockCredentialsTypesPin
        strings.lockCredentialsTypesRfid = FrontendStrings.uiPanelConfigMatterLockCredentialsTypesRfid
        strings.lockCredentialsTypesFingerprint = FrontendStrings.uiPanelConfigMatterLockCredentialsTypesFingerprint
        strings.lockCredentialsTypesFingerVein = FrontendStrings.uiPanelConfigMatterLockCredentialsTypesFingerVein
        strings.lockCredentialsTypesFace = FrontendStrings.uiPanelConfigMatterLockCredentialsTypesFace
        strings.lockCredentialsTypesAliroCredential = FrontendStrings
            .uiPanelConfigMatterLockCredentialsTypesAliroCredential
        strings.lockCredentialsTypesAliroEvictable = FrontendStrings
            .uiPanelConfigMatterLockCredentialsTypesAliroEvictable
        strings.lockCredentialsTypesAliroNonEvictable = FrontendStrings
            .uiPanelConfigMatterLockCredentialsTypesAliroNonEvictable
        strings.lockEventsTitle = FrontendStrings.uiPanelConfigMatterLockEventsTitle
        strings.lockEventsTypesLock = FrontendStrings.uiPanelConfigMatterLockEventsTypesLock
        strings.lockEventsTypesUnlock = FrontendStrings.uiPanelConfigMatterLockEventsTypesUnlock
        strings.lockEventsTypesLockJammed = FrontendStrings.uiPanelConfigMatterLockEventsTypesLockJammed
        strings.lockEventsTypesLockFailure = FrontendStrings.uiPanelConfigMatterLockEventsTypesLockFailure
        strings.lockEventsTypesInvalidPin = FrontendStrings.uiPanelConfigMatterLockEventsTypesInvalidPin
        strings.lockEventsSourcesManual = FrontendStrings.uiPanelConfigMatterLockEventsSourcesManual
        strings.lockEventsSourcesPin = FrontendStrings.uiPanelConfigMatterLockEventsSourcesPin
        strings.lockEventsSourcesRemote = FrontendStrings.uiPanelConfigMatterLockEventsSourcesRemote
        strings.lockEventsSourcesAuto = FrontendStrings.uiPanelConfigMatterLockEventsSourcesAuto
        strings.lockEventsNoEvents = FrontendStrings.uiPanelConfigMatterLockEventsNoEvents
        strings.lockErrorsLoadFailed = FrontendStrings.uiPanelConfigMatterLockErrorsLoadFailed
        strings.lockErrorsSaveFailed = FrontendStrings.uiPanelConfigMatterLockErrorsSaveFailed
        strings.lockErrorsNotSupported = FrontendStrings.uiPanelConfigMatterLockErrorsNotSupported
        strings.lockErrorsNoUserManagement = FrontendStrings.uiPanelConfigMatterLockErrorsNoUserManagement
        strings.lockErrorsPinNotSupported = FrontendStrings.uiPanelConfigMatterLockErrorsPinNotSupported
        strings.lockErrorsNoCredentialTypesSupported = FrontendStrings
            .uiPanelConfigMatterLockErrorsNoCredentialTypesSupported
        strings.lockErrorsLearnMore = FrontendStrings.uiPanelConfigMatterLockErrorsLearnMore
        strings.lockErrorsUserNotFound = FrontendStrings.uiPanelConfigMatterLockErrorsUserNotFound
        strings.lockErrorsNameRequired = FrontendStrings.uiPanelConfigMatterLockErrorsNameRequired
        strings.lockErrorsPinRequired = FrontendStrings.uiPanelConfigMatterLockErrorsPinRequired
        strings.lockErrorsPinLength = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigMatterLockErrorsPinLength,
            ["min": $0, "max": $1]
        ) }
        strings.lockErrorsPinDigitsOnly = FrontendStrings.uiPanelConfigMatterLockErrorsPinDigitsOnly
        strings.lockErrorsPinPlaceholder = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigMatterLockErrorsPinPlaceholder,
            ["min": $0, "max": $1]
        ) }
        strings.lockConfirmDeleteUser = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigMatterLockConfirmDeleteUser,
            ["name": $0]
        ) }
        strings.lockConfirmDeleteCredential = FrontendStrings.uiPanelConfigMatterLockConfirmDeleteCredential
        strings.addDeviceAddDevice = FrontendStrings.uiDialogsMatterAddDeviceAddDevice
        strings.addDeviceAddDeviceFailed = FrontendStrings.uiDialogsMatterAddDeviceAddDeviceFailed
        strings.addDeviceCommissioningHeader = FrontendStrings.uiDialogsMatterAddDeviceCommissioningHeader
        strings.addDeviceCommissioningNote = FrontendStrings.uiDialogsMatterAddDeviceCommissioningNote
        strings.addDeviceMainHeader = FrontendStrings.uiDialogsMatterAddDeviceMainHeader
        strings.addDeviceMainQuestion = FrontendStrings.uiDialogsMatterAddDeviceMainQuestion
        strings.addDeviceMainAnswerNew = FrontendStrings.uiDialogsMatterAddDeviceMainAnswerNew
        strings.addDeviceMainAnswerNewDescription = FrontendStrings.uiDialogsMatterAddDeviceMainAnswerNewDescription
        strings.addDeviceMainAnswerExisting = FrontendStrings.uiDialogsMatterAddDeviceMainAnswerExisting
        strings.addDeviceMainAnswerExistingDescription = FrontendStrings
            .uiDialogsMatterAddDeviceMainAnswerExistingDescription
        strings.addDeviceNewHeader = FrontendStrings.uiDialogsMatterAddDeviceMainHeader
        strings.addDeviceNewNote = FrontendStrings.uiDialogsMatterAddDeviceNewNote
        strings.addDeviceNewDownloadApp = FrontendStrings.uiDialogsMatterAddDeviceNewDownloadApp
        strings.addDeviceNewPlaystore = FrontendStrings.uiPanelPageOnboardingWelcomePlaystore
        strings.addDeviceNewAppstore = FrontendStrings.uiPanelPageOnboardingWelcomeAppstore
        strings.addDeviceExistingHeader = FrontendStrings.uiDialogsMatterAddDeviceMainHeader
        strings.addDeviceExistingQuestion = FrontendStrings.uiDialogsMatterAddDeviceExistingQuestion
        strings.addDeviceExistingAnswerGoogleHome = FrontendStrings.uiDialogsMatterAddDeviceExistingAnswerGoogleHome
        strings.addDeviceExistingAnswerAppleHome = FrontendStrings.uiDialogsMatterAddDeviceExistingAnswerAppleHome
        strings.addDeviceExistingAnswerGeneric = FrontendStrings.uiDialogsMatterAddDeviceExistingAnswerGeneric
        strings.addDeviceGoogleHomeHeader = FrontendStrings.uiDialogsMatterAddDeviceGoogleHomeHeader
        strings.addDeviceGoogleHomeStep1 = FrontendStrings.uiDialogsMatterAddDeviceGoogleHomeStep1
        strings.addDeviceGoogleHomeStep2 = { FrontendStrings.format(
            FrontendStrings.uiDialogsMatterAddDeviceGoogleHomeStep2,
            ["linked_matter_apps_services": $0]
        ) }
        strings.addDeviceGoogleHomeStep3 = { FrontendStrings.format(
            FrontendStrings.uiDialogsMatterAddDeviceGoogleHomeStep3,
            ["link_apps_services": $0, "home_assistant": $1]
        ) }
        strings.addDeviceGoogleHomeLinkedMatterAppsServices = FrontendStrings
            .uiDialogsMatterAddDeviceGoogleHomeLinkedMatterAppsServices
        strings.addDeviceGoogleHomeLinkAppsServices = FrontendStrings.uiDialogsMatterAddDeviceGoogleHomeLinkAppsServices
        strings.addDeviceGoogleHomeNoHomeAssistant = FrontendStrings.uiDialogsMatterAddDeviceGoogleHomeNoHomeAssistant
        strings.addDeviceGoogleHomeRedirect = FrontendStrings.uiDialogsMatterAddDeviceGoogleHomeRedirect
        strings.addDeviceGoogleHomeFallbackHeader = FrontendStrings.uiDialogsMatterAddDeviceGoogleHomeFallbackHeader
        strings.addDeviceGoogleHomeFallbackStep1 = FrontendStrings.uiDialogsMatterAddDeviceGoogleHomeStep1
        strings.addDeviceGoogleHomeFallbackStep2 = { FrontendStrings.format(
            FrontendStrings.uiDialogsMatterAddDeviceGoogleHomeStep2,
            ["linked_matter_apps_services": $0]
        ) }
        strings.addDeviceGoogleHomeFallbackStep3 = { FrontendStrings.format(
            FrontendStrings.uiDialogsMatterAddDeviceGoogleHomeFallbackStep3,
            ["link_apps_services": $0, "use_pairing_code": $1]
        ) }
        strings.addDeviceGoogleHomeFallbackLinkedMatterAppsServices =
            FrontendStrings.uiDialogsMatterAddDeviceGoogleHomeLinkedMatterAppsServices
        strings.addDeviceGoogleHomeFallbackLinkAppsServices = FrontendStrings
            .uiDialogsMatterAddDeviceGoogleHomeLinkAppsServices
        strings.addDeviceGoogleHomeFallbackUsePairingCode = FrontendStrings
            .uiDialogsMatterAddDeviceGoogleHomeFallbackUsePairingCode
        strings.addDeviceGoogleHomeFallbackPairingCode = FrontendStrings
            .uiDialogsMatterAddDeviceGoogleHomeFallbackPairingCode
        strings.addDeviceGoogleHomeFallbackCodeInstructions = FrontendStrings
            .uiDialogsMatterAddDeviceGoogleHomeFallbackCodeInstructions
        strings.addDeviceAppleHomeHeader = FrontendStrings.uiDialogsMatterAddDeviceAppleHomeHeader
        strings.addDeviceAppleHomeStep1 = { FrontendStrings.format(
            FrontendStrings.uiDialogsMatterAddDeviceAppleHomeStep1,
            ["accessory_settings": $0]
        ) }
        strings.addDeviceAppleHomeStep2 = { FrontendStrings.format(
            FrontendStrings.uiDialogsMatterAddDeviceAppleHomeStep2,
            ["turn_on_pairing_mode": $0]
        ) }
        strings.addDeviceAppleHomeStep3 = FrontendStrings.uiDialogsMatterAddDeviceAppleHomeStep3
        strings.addDeviceAppleHomeAccessorySettings = FrontendStrings.uiDialogsMatterAddDeviceAppleHomeAccessorySettings
        strings.addDeviceAppleHomeTurnOnPairingMode = FrontendStrings.uiDialogsMatterAddDeviceAppleHomeTurnOnPairingMode
        strings.addDeviceAppleHomeSetupCode = FrontendStrings.uiDialogsMatterAddDeviceAppleHomeSetupCode
        strings.addDeviceAppleHomeCodeInstructions = FrontendStrings.uiDialogsMatterAddDeviceAppleHomeCodeInstructions
        strings.addDeviceGenericHeader = FrontendStrings.uiDialogsMatterAddDeviceGenericHeader
        strings.addDeviceGenericCodeInstructions = FrontendStrings.uiDialogsMatterAddDeviceGenericCodeInstructions
        strings.addDeviceGenericSetupCode = FrontendStrings.uiDialogsMatterAddDeviceGenericSetupCode
        strings.addDeviceDeviceAddedHeader = FrontendStrings.uiDialogsMatterAddDeviceDeviceAddedHeader
        strings.addDeviceDeviceAddedFinish = FrontendStrings.uiDialogsMatterAddDeviceDeviceAddedFinish
        strings.addDeviceDeviceAddedSkip = FrontendStrings.uiDialogsMatterAddDeviceDeviceAddedSkip
        return strings
    }
}
