import HADashboardPanelsKit
import Shared

extension IntegrationProtocol {
    /// "Add Zigbee device" and the others (`add_<domain>_device`).
    var addDeviceTitle: String {
        switch self {
        case .zha: FrontendStrings.uiPanelConfigIntegrationsAddZhaDevice
        case .zwaveJS: FrontendStrings.uiPanelConfigIntegrationsAddZwaveJsDevice
        case .matter: FrontendStrings.uiPanelConfigIntegrationsAddMatterDevice
        case .unknown: FrontendStrings.uiPanelConfigIntegrationsIntegrationPageAddDevice
        }
    }
}
