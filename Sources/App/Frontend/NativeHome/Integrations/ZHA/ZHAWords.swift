import HADashboardPanelsKit
import Shared

/// The frontend's words for a value of a fixed vocabulary.
enum ZHAWords {
    /// `ui.dialogs.zha_device_info.buttons.<action>`
    static func deviceAction(_ action: ZHADeviceAction) -> String {
        switch action {
        case .reconfigure: FrontendStrings.uiDialogsZhaDeviceInfoButtonsReconfigure
        case .add: FrontendStrings.uiDialogsZhaDeviceInfoButtonsAdd
        case .manage: FrontendStrings.uiDialogsZhaDeviceInfoButtonsManage
        case .viewNetwork: FrontendStrings.uiDialogsZhaDeviceInfoButtonsViewNetwork
        case .remove: FrontendStrings.uiDialogsZhaDeviceInfoButtonsRemove
        }
    }

    /// `ui.panel.config.integrations.config_entry.state.<state>`
    static func entryState(_ state: ConfigEntryState) -> String {
        switch state {
        case .loaded: FrontendStrings.uiPanelConfigIntegrationsConfigEntryStateLoaded
        case .setupError: FrontendStrings.uiPanelConfigIntegrationsConfigEntryStateSetupError
        case .migrationError: FrontendStrings.uiPanelConfigIntegrationsConfigEntryStateMigrationError
        case .setupRetry: FrontendStrings.uiPanelConfigIntegrationsConfigEntryStateSetupRetry
        case .notLoaded: FrontendStrings.uiPanelConfigIntegrationsConfigEntryStateNotLoaded
        case .failedUnload: FrontendStrings.uiPanelConfigIntegrationsConfigEntryStateFailedUnload
        case .setupInProgress: FrontendStrings.uiPanelConfigIntegrationsConfigEntryStateSetupInProgress
        case .unloadInProgress: FrontendStrings.uiPanelConfigIntegrationsConfigEntryStateUnloadInProgress
        case .unknown: FrontendStrings.uiDialogsZhaDeviceInfoUnknown
        }
    }

    /// `computeZHADeviceType`.
    static func deviceType(_ type: ZHADeviceType) -> String {
        switch type {
        case .coordinator: FrontendStrings.uiPanelConfigZhaVisualizationCoordinator
        case .router: FrontendStrings.uiPanelConfigZhaVisualizationRouter
        case .endDevice: FrontendStrings.uiPanelConfigZhaVisualizationEndDevice
        case .greenPower: FrontendStrings.uiPanelConfigZhaVisualizationGreenPower
        case .unknown: FrontendStrings.uiDialogsZhaDeviceInfoUnknown
        }
    }

    /// `ui.panel.config.zha.device_pairing_card.<status>`
    static func pairingTitle(_ status: ZHAPairingStatus) -> String {
        switch status {
        case .paired: FrontendStrings.uiPanelConfigZhaDevicePairingCardPAIRED
        case .interviewComplete: FrontendStrings.uiPanelConfigZhaDevicePairingCardINTERVIEWCOMPLETE
        case .configured: FrontendStrings.uiPanelConfigZhaDevicePairingCardCONFIGURED
        case .initialized: FrontendStrings.uiPanelConfigZhaDevicePairingCardINITIALIZED
        case .unknown: ""
        }
    }

    /// `ui.panel.config.zha.device_pairing_card.<status>_status_text`
    static func pairingStatusText(_ status: ZHAPairingStatus) -> String {
        switch status {
        case .paired: FrontendStrings.uiPanelConfigZhaDevicePairingCardPAIREDStatusText
        case .interviewComplete: FrontendStrings.uiPanelConfigZhaDevicePairingCardINTERVIEWCOMPLETEStatusText
        case .configured: FrontendStrings.uiPanelConfigZhaDevicePairingCardCONFIGUREDStatusText
        case .initialized: FrontendStrings.uiPanelConfigZhaDevicePairingCardINITIALIZEDStatusText
        case .unknown: ""
        }
    }

    /// `ui.panel.config.zha.device_page.tabs.<tab>`
    static func deviceTab(_ tab: ZHADeviceTab) -> String {
        switch tab {
        case .clusters: FrontendStrings.uiPanelConfigZhaDevicePageTabsClusters
        case .bindings: FrontendStrings.uiPanelConfigZhaDevicePageTabsBindings
        case .signature: FrontendStrings.uiPanelConfigZhaDevicePageTabsSignature
        case .neighbors: FrontendStrings.uiPanelConfigZhaDevicePageTabsNeighbors
        }
    }

    /// `ui.panel.config.zha.network_health.signal_<band>`, with how many devices are in it.
    static func signalBand(_ band: ZHASignalBand, _ count: Int) -> String {
        switch band {
        case .strong: FrontendStrings.format(
                FrontendStrings.uiPanelConfigZhaNetworkHealthSignalStrong,
                ["count": count]
            )
        case .fair: FrontendStrings.format(FrontendStrings.uiPanelConfigZhaNetworkHealthSignalFair, ["count": count])
        case .weak: FrontendStrings.format(FrontendStrings.uiPanelConfigZhaNetworkHealthSignalWeak, ["count": count])
        case .offline: FrontendStrings.format(
                FrontendStrings.uiPanelConfigZhaNetworkHealthSignalOffline,
                ["count": count]
            )
        case .unknown: "\(count)"
        }
    }

    /// `ui.panel.config.zha.network_health.<finding>`
    static func finding(_ finding: ZHAHealthFinding) -> String {
        switch finding {
        case .offline: FrontendStrings.uiPanelConfigZhaNetworkHealthOffline
        case .setupUnfinished: FrontendStrings.uiPanelConfigZhaNetworkHealthSetupUnfinished
        case .weakSignal: FrontendStrings.uiPanelConfigZhaNetworkHealthWeakSignal
        case .lowBattery: FrontendStrings.uiPanelConfigZhaNetworkHealthLowBattery
        }
    }

    /// How many entities an endpoint has: `groups.no_entities`, `entity_count`, `entity_count_plural`.
    static func entitySummary(_ count: Int) -> String {
        switch count {
        case 0: FrontendStrings.uiPanelConfigZhaGroupsNoEntities
        case 1: FrontendStrings.format(FrontendStrings.uiPanelConfigZhaGroupsEntityCount, ["count": count])
        default: FrontendStrings.format(FrontendStrings.uiPanelConfigZhaGroupsEntityCountPlural, ["count": count])
        }
    }
}
