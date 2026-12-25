import HADashboardPanelsKit
import Shared

extension DashboardModbusStrings {
    /// The Modbus panel's words in the user's language, from the app's translations.
    static var app: DashboardModbusStrings {
        var strings = DashboardModbusStrings()
        strings.title = FrontendStrings.uiPanelConfigModbusTitle
        strings.statusSummary = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigModbusStatusSummary,
            ["units": $0, "total": $1]
        ) }
        strings.connections = FrontendStrings.uiPanelConfigModbusConnections
        strings.connectionsDescription = FrontendStrings.uiPanelConfigModbusConnectionsDescription
        strings.configuredInYaml = FrontendStrings.uiPanelConfigModbusConfiguredInYaml
        strings.stateConnected = FrontendStrings.uiPanelConfigModbusStateConnected
        strings.stateNotConnected = FrontendStrings.uiPanelConfigModbusStateNotConnected
        strings.stateOpen = FrontendStrings.uiPanelConfigModbusStateOpen
        strings.stateClosed = FrontendStrings.uiPanelConfigModbusStateClosed
        strings.noConnections = FrontendStrings.uiPanelConfigModbusNoConnections
        strings.noConnectionsDescription = FrontendStrings.uiPanelConfigModbusNoConnectionsDescription
        strings.loadingError = FrontendStrings.uiPanelConfigModbusLoadingError
        strings.units = { FrontendStrings.format(FrontendStrings.uiPanelConfigModbusUnits, ["count": $0, "ids": $1]) }
        strings.viewSerialPort = FrontendStrings.uiPanelConfigModbusViewSerialPort
        strings.transportTcp = FrontendStrings.uiPanelConfigModbusTransportTcp
        strings.transportUdp = FrontendStrings.uiPanelConfigModbusTransportUdp
        strings.transportSerial = FrontendStrings.uiPanelConfigModbusTransportSerial
        return strings
    }
}
