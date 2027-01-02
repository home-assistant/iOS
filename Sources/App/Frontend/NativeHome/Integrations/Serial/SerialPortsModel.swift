import HADashboardPanelsKit
import SwiftUI

/// The server's serial ports, and those Modbus talks over, read together and shown together.
@MainActor
final class SerialPortsModel: ObservableObject {
    /// What one reading of the server said.
    struct Reading {
        let ports: SerialPorts
        /// The paths Modbus's serial connections are open on.
        let modbusDevices: Set<String>
    }

    @Published private(set) var state = DashboardSystemLoadState<Reading>.loading
    /// How many times the ports were asked for: only the last answer is shown.
    private var readings = 0

    /// Modbus only says more of the ports: that it cannot be read is no failure.
    func load(
        runsModbus: Bool,
        send: @escaping (IntegrationsServerRequest) async -> Result<HADashboardValue, DashboardPanelError>
    ) async {
        readings += 1
        let reading = readings
        async let ports = send(.serial(.ports))
        var modbusDevices: Set<String> = []
        if runsModbus, case let .success(value) = await send(.modbus(.connections)) {
            modbusDevices = Set(ModbusConnection.list(from: value).compactMap(\.serialDevice))
        }
        let answer = await ports
        guard reading == readings else {
            return
        }
        switch answer {
        case let .success(value):
            state = .loaded(Reading(ports: SerialPorts(SerialPort.list(from: value)), modbusDevices: modbusDevices))
        case let .failure(failure):
            state = .failed(failure.message)
        }
    }
}
