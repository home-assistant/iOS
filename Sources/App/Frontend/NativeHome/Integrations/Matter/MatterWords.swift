import HADashboardPanelsKit
import Shared

/// The frontend's words for a value of a fixed vocabulary.
enum MatterWords {
    /// What the map calls each kind of node (`ui.panel.config.matter.visualization.<kind>`).
    static func category(_ category: MatterTopologyNodeCategory) -> String {
        switch category {
        case .borderRouter: FrontendStrings.uiPanelConfigMatterVisualizationBorderRouter
        case .router: FrontendStrings.uiPanelConfigMatterVisualizationRouter
        case .endDevice: FrontendStrings.uiPanelConfigMatterVisualizationEndDevice
        case .wifiAccessPoint: FrontendStrings.uiPanelConfigMatterVisualizationWifiAp
        case .offline: FrontendStrings.uiPanelConfigMatterVisualizationOffline
        case .unknown: FrontendStrings.uiPanelConfigMatterVisualizationUnknownDevices
        case .bridge: FrontendStrings.uiPanelConfigMatterVisualizationBridged
        }
    }

    /// `ui.panel.config.matter.device_actions.<action>`
    static func deviceAction(_ action: MatterDeviceAction) -> String {
        switch action {
        case .openCommissioningWindow: FrontendStrings.uiPanelConfigMatterDeviceActionsOpenCommissioningWindow
        case .manageFabrics: FrontendStrings.uiPanelConfigMatterDeviceActionsManageFabrics
        case .reinterview: FrontendStrings.uiPanelConfigMatterDeviceActionsReinterviewDevice
        case .viewThreadNetwork: FrontendStrings.uiPanelConfigMatterDeviceActionsViewThreadNetwork
        case .manageLock: FrontendStrings.uiPanelConfigMatterDeviceActionsManageLock
        case .ping: FrontendStrings.uiPanelConfigMatterDeviceActionsPingDevice
        }
    }

    /// `ui.panel.config.matter.lock.events.types.<type>`; the type's own name for one that has no
    /// words.
    static func lockEvent(_ type: MatterLockEventType) -> String {
        switch type {
        case .lock: FrontendStrings.uiPanelConfigMatterLockEventsTypesLock
        case .unlock: FrontendStrings.uiPanelConfigMatterLockEventsTypesUnlock
        case .lockJammed: FrontendStrings.uiPanelConfigMatterLockEventsTypesLockJammed
        case .lockFailure: FrontendStrings.uiPanelConfigMatterLockEventsTypesLockFailure
        case .invalidPin: FrontendStrings.uiPanelConfigMatterLockEventsTypesInvalidPin
        case .unknown: type.rawValue
        }
    }

    /// `ui.panel.config.matter.lock.users.user_type.<type>`
    static func lockUserType(_ type: MatterLockUserType) -> String {
        switch type {
        case .unrestrictedUser: FrontendStrings.uiPanelConfigMatterLockUsersUserTypeUnrestrictedUser
        case .yearDayScheduleUser: FrontendStrings.uiPanelConfigMatterLockUsersUserTypeYearDayScheduleUser
        case .weekDayScheduleUser: FrontendStrings.uiPanelConfigMatterLockUsersUserTypeWeekDayScheduleUser
        case .programmingUser: FrontendStrings.uiPanelConfigMatterLockUsersUserTypeProgrammingUser
        case .nonAccessUser: FrontendStrings.uiPanelConfigMatterLockUsersUserTypeNonAccessUser
        case .forcedUser: FrontendStrings.uiPanelConfigMatterLockUsersUserTypeForcedUser
        case .disposableUser: FrontendStrings.uiPanelConfigMatterLockUsersUserTypeDisposableUser
        case .expiringUser: FrontendStrings.uiPanelConfigMatterLockUsersUserTypeExpiringUser
        case .scheduleRestrictedUser: FrontendStrings.uiPanelConfigMatterLockUsersUserTypeScheduleRestrictedUser
        case .remoteOnlyUser: FrontendStrings.uiPanelConfigMatterLockUsersUserTypeRemoteOnlyUser
        case .unknown: type.rawValue
        }
    }

    /// `ui.panel.config.matter.lock.users.user_types.<type>.label` and `.description`, for the
    /// kinds of access the editor offers; any other kind goes by its name alone.
    static func lockSimpleUserType(_ type: MatterLockUserType) -> (label: String, description: String?) {
        switch type {
        case .unrestrictedUser:
            (
                FrontendStrings.uiPanelConfigMatterLockUsersUserTypesUnrestrictedUserLabel,
                FrontendStrings.uiPanelConfigMatterLockUsersUserTypesUnrestrictedUserDescription
            )
        case .disposableUser:
            (
                FrontendStrings.uiPanelConfigMatterLockUsersUserTypesDisposableUserLabel,
                FrontendStrings.uiPanelConfigMatterLockUsersUserTypesDisposableUserDescription
            )
        default:
            (lockUserType(type), nil)
        }
    }

    /// `ui.panel.config.matter.lock.errors.<error>`
    static func lockFormError(_ error: MatterLockUserFormError) -> String {
        switch error {
        case .nameRequired: FrontendStrings.uiPanelConfigMatterLockErrorsNameRequired
        case .pinRequired: FrontendStrings.uiPanelConfigMatterLockErrorsPinRequired
        case let .pinLength(minimum, maximum): FrontendStrings.format(
                FrontendStrings.uiPanelConfigMatterLockErrorsPinLength,
                ["min": String(minimum), "max": String(maximum)]
            )
        case .pinDigitsOnly: FrontendStrings.uiPanelConfigMatterLockErrorsPinDigitsOnly
        }
    }

    /// `ui.panel.config.matter.network_type.<type>`
    static func networkType(_ type: MatterNetworkType) -> String {
        switch type {
        case .thread: FrontendStrings.uiPanelConfigMatterNetworkTypeThread
        case .wifi: FrontendStrings.uiPanelConfigMatterNetworkTypeWifi
        case .ethernet: FrontendStrings.uiPanelConfigMatterNetworkTypeEthernet
        case .unknown: FrontendStrings.uiPanelConfigMatterNetworkTypeUnknown
        }
    }

    /// `ui.panel.config.matter.node_type.<type>`
    static func nodeType(_ type: MatterNodeType) -> String {
        switch type {
        case .endDevice: FrontendStrings.uiPanelConfigMatterNodeTypeEndDevice
        case .sleepyEndDevice: FrontendStrings.uiPanelConfigMatterNodeTypeSleepyEndDevice
        case .routingEndDevice: FrontendStrings.uiPanelConfigMatterNodeTypeRoutingEndDevice
        case .bridge: FrontendStrings.uiPanelConfigMatterNodeTypeBridge
        case .unknown: FrontendStrings.uiPanelConfigMatterNodeTypeUnknown
        }
    }
}
