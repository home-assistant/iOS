import Foundation
import HADashboardPanelsKit

/// The words the Zigbee pages look up by a value of a fixed vocabulary.
extension DashboardZHAStrings {
    /// `ui.panel.config.integrations.config_entry.state.<state>`
    func entryState(_ state: ConfigEntryState) -> String {
        switch state {
        case .loaded: entryStateLoaded
        case .setupError: entryStateSetupError
        case .migrationError: entryStateMigrationError
        case .setupRetry: entryStateSetupRetry
        case .notLoaded: entryStateNotLoaded
        case .failedUnload: entryStateFailedUnload
        case .setupInProgress: entryStateSetupInProgress
        case .unloadInProgress: entryStateUnloadInProgress
        case .unknown: deviceInfoUnknown
        }
    }

    /// `computeZHADeviceType`.
    func deviceType(_ type: ZHADeviceType) -> String {
        switch type {
        case .coordinator: visualizationCoordinator
        case .router: visualizationRouter
        case .endDevice: visualizationEndDevice
        case .greenPower: visualizationGreenPower
        case .unknown: deviceInfoUnknown
        }
    }

    /// `ui.panel.config.zha.device_pairing_card.<status>`
    func pairingTitle(_ status: ZHAPairingStatus) -> String {
        switch status {
        case .paired: devicePairingCardPaired
        case .interviewComplete: devicePairingCardInterviewComplete
        case .configured: devicePairingCardConfigured
        case .initialized: devicePairingCardInitialized
        case .unknown: ""
        }
    }

    /// `ui.panel.config.zha.device_pairing_card.<status>_status_text`
    func pairingStatusText(_ status: ZHAPairingStatus) -> String {
        switch status {
        case .paired: devicePairingCardPairedStatusText
        case .interviewComplete: devicePairingCardInterviewCompleteStatusText
        case .configured: devicePairingCardConfiguredStatusText
        case .initialized: devicePairingCardInitializedStatusText
        case .unknown: ""
        }
    }

    /// `ui.panel.config.zha.device_page.tabs.<tab>`
    func deviceTab(_ tab: ZHADeviceTab) -> String {
        switch tab {
        case .clusters: devicePageTabsClusters
        case .bindings: devicePageTabsBindings
        case .signature: devicePageTabsSignature
        case .neighbors: devicePageTabsNeighbors
        }
    }

    /// `ui.panel.config.zha.network_health.signal_<band>`, with how many devices are in it.
    func signalBand(_ band: ZHASignalBand, _ count: Int) -> String {
        switch band {
        case .strong: networkHealthSignalStrong(count)
        case .fair: networkHealthSignalFair(count)
        case .weak: networkHealthSignalWeak(count)
        case .offline: networkHealthSignalOffline(count)
        case .unknown: "\(count)"
        }
    }

    /// `ui.panel.config.zha.network_health.<finding>`
    func finding(_ finding: ZHAHealthFinding) -> String {
        switch finding {
        case .offline: networkHealthOffline
        case .setupUnfinished: networkHealthSetupUnfinished
        case .weakSignal: networkHealthWeakSignal
        case .lowBattery: networkHealthLowBattery
        }
    }

    /// How many entities an endpoint has: `groups.no_entities`, `entity_count`, `entity_count_plural`.
    func entitySummary(_ count: Int) -> String {
        switch count {
        case 0: groupsNoEntities
        case 1: groupsEntityCount(count)
        default: groupsEntityCountPlural(count)
        }
    }
}
