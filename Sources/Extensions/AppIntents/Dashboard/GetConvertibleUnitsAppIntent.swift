import AppIntents
import Foundation
import Shared

/// Reads the units a sensor or a number of a device class can be shown in, as JSON: the units
/// the server can convert between.
struct GetConvertibleUnitsAppIntent: AppIntent, DashboardServerAppIntent {
    static var title: LocalizedStringResource = "Get convertible units"
    static var isDiscoverable: Bool = false

    // No translation needed below, this is not a discoverable intent
    /// The identifier of the server to ask.
    @Parameter(title: "Server")
    var serverId: String

    /// Whether the entity is a number, which has units of its own. A sensor otherwise.
    @Parameter(title: "Is number")
    var isNumber: Bool

    @Parameter(title: "Device class")
    var deviceClass: String

    init() {}

    init(serverId: String, isNumber: Bool, deviceClass: String) {
        self.serverId = serverId
        self.isNumber = isNumber
        self.deviceClass = deviceClass
    }

    func perform() async throws -> some IntentResult & ReturnsValue<String> {
        try await .result(value: AppIntentServerAPI.reply(
            to: isNumber ? .numberConvertibleUnits : .sensorConvertibleUnits,
            on: server(),
            data: ["device_class": deviceClass]
        ))
    }
}
