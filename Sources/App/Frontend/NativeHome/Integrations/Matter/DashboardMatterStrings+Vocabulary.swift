import Foundation
import HADashboardPanelsKit

/// The words the Matter pages look up by a value of a fixed vocabulary.
extension DashboardMatterStrings {
    /// What the map calls each kind of node (`ui.panel.config.matter.visualization.<kind>`).
    func category(_ category: MatterTopologyNodeCategory) -> String {
        switch category {
        case .borderRouter: visualizationBorderRouter
        case .router: visualizationRouter
        case .endDevice: visualizationEndDevice
        case .wifiAccessPoint: visualizationWifiAp
        case .offline: visualizationOffline
        case .unknown: visualizationUnknownDevices
        case .bridge: visualizationBridged
        }
    }
}
