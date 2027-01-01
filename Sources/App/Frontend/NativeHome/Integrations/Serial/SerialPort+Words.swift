import HADashboardPanelsKit
import Shared

extension SerialPortField {
    /// What the port's information calls it (`ui.panel.config.serial.fields`).
    var title: String {
        switch self {
        case .device: FrontendStrings.uiPanelConfigSerialFieldsDevice
        case .resolvedDevice: FrontendStrings.uiPanelConfigSerialFieldsResolvedDevice
        case .description: FrontendStrings.uiPanelConfigSerialFieldsDescription
        case .manufacturer: FrontendStrings.uiPanelConfigSerialFieldsManufacturer
        case .interfaceDescription: FrontendStrings.uiPanelConfigSerialFieldsInterfaceDescription
        case .interfaceNumber: FrontendStrings.uiPanelConfigSerialFieldsInterfaceNumber
        case .serialNumber: FrontendStrings.uiPanelConfigSerialFieldsSerialNumber
        case .vendorId: FrontendStrings.uiPanelConfigSerialFieldsVid
        case .productId: FrontendStrings.uiPanelConfigSerialFieldsPid
        case .deviceRevision: FrontendStrings.uiPanelConfigSerialFieldsBcdDevice
        }
    }
}

extension SerialPorts {
    /// Whether every port in use is connected, in words.
    var status: String {
        disconnected.isEmpty
            ? FrontendStrings.uiPanelConfigSerialStatusOk
            : FrontendStrings.uiPanelConfigSerialStatusDisconnected
    }

    /// How many of the connected ports are in use, and how many are missing.
    var summary: String {
        let summary = FrontendStrings.format(
            FrontendStrings.uiPanelConfigSerialStatusSummary,
            ["in_use": connected.count, "total": presentCount]
        )
        guard !disconnected.isEmpty else {
            return summary
        }
        let missing = FrontendStrings.format(
            FrontendStrings.uiPanelConfigSerialStatusSummaryDisconnected,
            ["count": disconnected.count]
        )
        return "\(summary) · \(missing)"
    }
}
