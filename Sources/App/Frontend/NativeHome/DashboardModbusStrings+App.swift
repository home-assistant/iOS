import HADashboardPanelsKit
import Shared

private typealias Words = L10n.NativeHome.Integrations.Modbus

extension DashboardModbusStrings {
    /// The Modbus panel's words in the user's language, from the app's translations.
    static var app: DashboardModbusStrings {
        var strings = DashboardModbusStrings()
        strings.title = Words.title
        strings.statusSummary = { a0, a1 in
            switch (a0 == 1, a1 == 1) {
            case (true, true): Words.StatusSummary.oneOne(a0, a1)
            case (true, false): Words.StatusSummary.oneOther(a0, a1)
            case (false, true): Words.StatusSummary.otherOne(a0, a1)
            case (false, false): Words.StatusSummary.otherOther(a0, a1)
            }
        }
        strings.connections = Words.connections
        strings.connectionsDescription = Words.connectionsDescription
        strings.configuredInYaml = Words.configuredInYaml
        strings.stateConnected = Words.stateConnected
        strings.stateNotConnected = Words.stateNotConnected
        strings.stateOpen = Words.stateOpen
        strings.stateClosed = Words.stateClosed
        strings.noConnections = Words.noConnections
        strings.noConnectionsDescription = Words.noConnectionsDescription
        strings.loadingError = Words.loadingError
        strings.units = { a0, a1 in
            a0 == 1
                ? Words.Units.one(a1)
                : Words.Units.other(a1)
        }
        strings.viewSerialPort = Words.viewSerialPort
        strings.transportTcp = Words.transportTcp
        strings.transportUdp = Words.transportUdp
        strings.transportSerial = Words.transportSerial
        return strings
    }
}
