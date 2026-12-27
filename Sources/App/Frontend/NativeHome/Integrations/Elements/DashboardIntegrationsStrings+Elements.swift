import HADashboardPanelsKit

extension DashboardZHAStrings {
    /// `ui.dialogs.zha_device_info.buttons.<action>`
    func deviceAction(_ action: ZHADeviceAction) -> String {
        switch action {
        case .reconfigure: deviceInfoButtonsReconfigure
        case .add: deviceInfoButtonsAdd
        case .manage: deviceInfoButtonsManage
        case .viewNetwork: deviceInfoButtonsViewNetwork
        case .remove: deviceInfoButtonsRemove
        }
    }
}

extension DashboardZWaveJSStrings {
    /// `ui.panel.config.zwave_js.device_info.<action>`, and the few the frontend words otherwise.
    func deviceAction(_ action: ZWaveJSDeviceAction, shared: DashboardIntegrationsStrings) -> String {
        switch action {
        case .addNode: commonAddNode
        case .deviceConfig: deviceInfoDeviceConfig
        case .reinterview: deviceInfoReinterviewDevice
        case .refreshValues: deviceInfoRefreshValues
        case .rebuildRoutes: deviceInfoRebuildRoutes
        case .nodeStatistics: deviceInfoNodeStatistics
        case .manageCredentials: credentialsManage
        case .updateFirmware: deviceInfoUpdateFirmware
        case .hardResetController: deviceInfoHardResetController
        case .remove, .unprovision: shared.remove
        }
    }
}

extension DashboardZWaveJSStrings {
    /// `ui.panel.config.zwave_js.route_statistics.protocol.protocol_data_rate.<rate>`
    func routeProtocol(_ rate: ZWaveJSProtocolDataRate) -> String {
        switch rate {
        case .zwave9k6: routeStatisticsProtocolProtocolDataRateZWave9k6
        case .zwave40k: routeStatisticsProtocolProtocolDataRateZWave40k
        case .zwave100k: routeStatisticsProtocolProtocolDataRateZWave100k
        case .longRange100k: routeStatisticsProtocolProtocolDataRateLongRange100k
        case .unknown: ""
        }
    }

    /// `ui.panel.config.zwave_js.route_statistics.data_rate.protocol_data_rate.<rate>`
    func routeDataRate(_ rate: ZWaveJSProtocolDataRate) -> String {
        switch rate {
        case .zwave9k6: routeStatisticsDataRateProtocolDataRateZWave9k6
        case .zwave40k: routeStatisticsDataRateProtocolDataRateZWave40k
        case .zwave100k: routeStatisticsDataRateProtocolDataRateZWave100k
        case .longRange100k: routeStatisticsDataRateProtocolDataRateLongRange100k
        case .unknown: ""
        }
    }
}

extension DashboardMatterStrings {
    /// `ui.panel.config.matter.device_actions.<action>`
    func deviceAction(_ action: MatterDeviceAction) -> String {
        switch action {
        case .openCommissioningWindow: deviceActionsOpenCommissioningWindow
        case .manageFabrics: deviceActionsManageFabrics
        case .reinterview: deviceActionsReinterviewDevice
        case .viewThreadNetwork: deviceActionsViewThreadNetwork
        case .manageLock: deviceActionsManageLock
        case .ping: deviceActionsPingDevice
        }
    }

    /// `ui.panel.config.matter.lock.events.types.<type>`; the type's own name for one that has no
    /// words.
    func lockEvent(_ type: MatterLockEventType) -> String {
        switch type {
        case .lock: lockEventsTypesLock
        case .unlock: lockEventsTypesUnlock
        case .lockJammed: lockEventsTypesLockJammed
        case .lockFailure: lockEventsTypesLockFailure
        case .invalidPin: lockEventsTypesInvalidPin
        case .unknown: type.rawValue
        }
    }

    /// `ui.panel.config.matter.lock.users.user_type.<type>`
    func lockUserType(_ type: MatterLockUserType) -> String {
        switch type {
        case .unrestrictedUser: lockUsersUserTypeUnrestrictedUser
        case .yearDayScheduleUser: lockUsersUserTypeYearDayScheduleUser
        case .weekDayScheduleUser: lockUsersUserTypeWeekDayScheduleUser
        case .programmingUser: lockUsersUserTypeProgrammingUser
        case .nonAccessUser: lockUsersUserTypeNonAccessUser
        case .forcedUser: lockUsersUserTypeForcedUser
        case .disposableUser: lockUsersUserTypeDisposableUser
        case .expiringUser: lockUsersUserTypeExpiringUser
        case .scheduleRestrictedUser: lockUsersUserTypeScheduleRestrictedUser
        case .remoteOnlyUser: lockUsersUserTypeRemoteOnlyUser
        case .unknown: type.rawValue
        }
    }

    /// `ui.panel.config.matter.lock.users.user_types.<type>.label` and `.description`, for the
    /// kinds of access the editor offers; any other kind goes by its name alone.
    func lockSimpleUserType(_ type: MatterLockUserType) -> (label: String, description: String?) {
        switch type {
        case .unrestrictedUser:
            (lockUsersUserTypesUnrestrictedUserLabel, lockUsersUserTypesUnrestrictedUserDescription)
        case .disposableUser:
            (lockUsersUserTypesDisposableUserLabel, lockUsersUserTypesDisposableUserDescription)
        default:
            (lockUserType(type), nil)
        }
    }

    /// `ui.panel.config.matter.lock.errors.<error>`
    func lockFormError(_ error: MatterLockUserFormError) -> String {
        switch error {
        case .nameRequired: lockErrorsNameRequired
        case .pinRequired: lockErrorsPinRequired
        case let .pinLength(minimum, maximum): lockErrorsPinLength(String(minimum), String(maximum))
        case .pinDigitsOnly: lockErrorsPinDigitsOnly
        }
    }

    /// `ui.panel.config.matter.network_type.<type>`
    func networkType(_ type: MatterNetworkType) -> String {
        switch type {
        case .thread: networkTypeThread
        case .wifi: networkTypeWifi
        case .ethernet: networkTypeEthernet
        case .unknown: networkTypeUnknown
        }
    }

    /// `ui.panel.config.matter.node_type.<type>`
    func nodeType(_ type: MatterNodeType) -> String {
        switch type {
        case .endDevice: nodeTypeEndDevice
        case .sleepyEndDevice: nodeTypeSleepyEndDevice
        case .routingEndDevice: nodeTypeRoutingEndDevice
        case .bridge: nodeTypeBridge
        case .unknown: nodeTypeUnknown
        }
    }
}
