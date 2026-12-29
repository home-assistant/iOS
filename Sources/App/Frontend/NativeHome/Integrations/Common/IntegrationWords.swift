import HADashboardPanelsKit
import Shared

/// The frontend's words for a value of a fixed vocabulary.
enum IntegrationWords {
    /// `ui.panel.config.dashboard.<page>.main`
    static func pageTitle(_ value: ConnectivityPage) -> String {
        switch value {
        case .matter: FrontendStrings.uiPanelConfigDashboardMatterMain
        case .zha: FrontendStrings.uiPanelConfigDashboardZhaMain
        case .zwaveJS: FrontendStrings.uiPanelConfigDashboardZwaveJsMain
        case .knx: FrontendStrings.uiPanelConfigDashboardKnxMain
        case .lorawan: FrontendStrings.uiPanelConfigDashboardLorawanMain
        case .mqtt: FrontendStrings.uiPanelConfigDashboardMqttMain
        case .thread: FrontendStrings.uiPanelConfigDashboardThreadMain
        case .bluetooth: FrontendStrings.uiPanelConfigDashboardBluetoothMain
        case .serial: FrontendStrings.uiPanelConfigDashboardSerialMain
        case .modbus: FrontendStrings.uiPanelConfigDashboardModbusMain
        case .infrared: FrontendStrings.uiPanelConfigDashboardInfraredMain
        case .radioFrequency: FrontendStrings.uiPanelConfigDashboardRadioFrequencyMain
        case .insteon: FrontendStrings.uiPanelConfigDashboardInsteonMain
        case .tags: FrontendStrings.uiPanelConfigDashboardTagsMain
        }
    }

    /// `ui.panel.config.dashboard.<page>.secondary`
    static func pageDescription(_ value: ConnectivityPage) -> String {
        switch value {
        case .matter: FrontendStrings.uiPanelConfigDashboardMatterSecondary
        case .zha: FrontendStrings.uiPanelConfigDashboardZhaSecondary
        case .zwaveJS: FrontendStrings.uiPanelConfigDashboardZwaveJsSecondary
        case .knx: FrontendStrings.uiPanelConfigDashboardKnxSecondary
        case .lorawan: FrontendStrings.uiPanelConfigDashboardLorawanSecondary
        case .mqtt: FrontendStrings.uiPanelConfigDashboardMqttSecondary
        case .thread: FrontendStrings.uiPanelConfigDashboardThreadSecondary
        case .bluetooth: FrontendStrings.uiPanelConfigDashboardBluetoothSecondary
        case .serial: FrontendStrings.uiPanelConfigDashboardSerialSecondary
        case .modbus: FrontendStrings.uiPanelConfigDashboardModbusSecondary
        case .infrared: FrontendStrings.uiPanelConfigDashboardInfraredSecondary
        case .radioFrequency: FrontendStrings.uiPanelConfigDashboardRadioFrequencySecondary
        case .insteon: FrontendStrings.uiPanelConfigDashboardInsteonSecondary
        case .tags: FrontendStrings.uiPanelConfigDashboardTagsSecondary
        }
    }
}
