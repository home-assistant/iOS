// swiftformat:disable hoistAwait hoistTry
import Foundation
import HADashboardPanelsKit
@testable import HomeAssistant
import Testing

/// What is shown of the serial ports when they are read more than once.
@MainActor
struct SerialPortsModelTests {
    private static func ports(_ device: String) -> HADashboardValue {
        [["device": .string(device), "present": true, "consumers": []]]
    }

    /// The list is pulled while the button's reading is on its way: the older answer, which comes last, is
    /// not shown.
    @Test func anOlderAnswerDoesNotTakeThePlaceOfANewerOne() async {
        let model = SerialPortsModel()
        let (gate, open) = AsyncStream.makeStream(of: Void.self)
        let (asked, ask) = AsyncStream.makeStream(of: Void.self)
        let older = Task {
            await model.load(runsModbus: false) { _ in
                ask.finish()
                for await _ in gate {}
                return .success(Self.ports("/dev/older"))
            }
        }
        for await _ in asked {}
        await model.load(runsModbus: false) { _ in .success(Self.ports("/dev/newer")) }
        #expect(model.state.value?.ports.available.map(\.device) == ["/dev/newer"])

        open.finish()
        await older.value
        #expect(model.state.value?.ports.available.map(\.device) == ["/dev/newer"])
    }

    @Test func thePortsAreShownWithoutModbusWhenItCannotBeRead() async {
        let model = SerialPortsModel()
        await model.load(runsModbus: true) { request in
            if case .serial = request {
                return .success(Self.ports("/dev/ttyUSB0"))
            }
            return .failure(DashboardPanelError(message: "Not now"))
        }
        #expect(model.state.value?.modbusDevices == [])
        #expect(model.state.value?.ports.isEmpty == false)
    }

    @Test func whatTheServerSaysOfAFailureIsKept() async {
        let model = SerialPortsModel()
        await model.load(runsModbus: false) { _ in .failure(DashboardPanelError(message: "No access")) }
        guard case let .failed(message) = model.state else {
            Issue.record("The ports were not read")
            return
        }
        #expect(message == "No access")
    }
}
