// swiftformat:disable hoistAwait hoistTry
import Foundation
@testable import HADashboardPanelsKit
import HADashboardUIKit
import Testing

/// The devices a flow added: which there are, what of them is changed, and what the server is sent.
@MainActor
struct DataEntryFlowDevicesModelTests {
    private final class Server {
        var devices: HADashboardValue = [
            ["id": "bridge", "name": "Bridge", "area_id": "hallway", "config_entries": ["hue"]],
            ["id": "lamp", "name": "Lamp", "config_entries": ["hue"]],
            ["id": "other", "name": "Other", "config_entries": ["zha"]],
        ]
        var entities: HADashboardValue? = [
            ["entity_id": "light.lamp", "platform": "hue", "device_id": "lamp"],
            ["entity_id": "sensor.lamp_power", "platform": "hue", "device_id": "lamp"],
            ["entity_id": "light.other", "platform": "zha", "device_id": "other"],
            ["entity_id": "sun.sun", "platform": "sun"],
        ]
        var newIds: HADashboardValue = ["light.lamp": "light.reading_lamp", "sensor.lamp_power": .null]
        /// What it says of a command it refuses.
        var refusals: [String: String] = [:]
        var requests: [RegistriesServerRequest] = []
        /// Called when the devices are read.
        var onRead: () -> Void = {}

        func config(_ request: ConfigServerRequest) -> Result<HADashboardValue, DashboardPanelError> {
            switch request {
            case .devices:
                onRead()
                return .success(devices)
            case .entities:
                return entities.map(Result.success) ?? .failure(DashboardPanelError(message: "Not read"))
            default:
                return .failure(DashboardPanelError(message: nil))
            }
        }

        func registries(_ request: RegistriesServerRequest) -> Result<HADashboardValue, DashboardPanelError> {
            requests.append(request)
            if let refusal = request.command.flatMap({ refusals[$0] }) {
                return .failure(DashboardPanelError(message: refusal))
            }
            if case .automaticEntityIds = request {
                return .success(newIds)
            }
            return .success(.null)
        }
    }

    private let server = Server()
    private let words = DashboardFlowStrings()

    private func model(
        entryId: String? = "hue",
        events: [HADashboardValue] = []
    ) async -> DataEntryFlowDevicesModel {
        let server = server
        let model = DataEntryFlowDevicesModel(
            entryId: entryId,
            config: { server.config($0) },
            registries: { server.registries($0) },
            changes: {
                AsyncStream { continuation in
                    events.forEach { continuation.yield($0) }
                    continuation.finish()
                }
            }
        )
        await model.follow()
        return model
    }

    private func edit(
        _ id: String,
        name: HADashboardValue? = nil,
        area: HADashboardValue? = nil,
        in model: DataEntryFlowDevicesModel
    ) throws {
        let device = try #require(model.devices.first { $0.id == id })
        var data = model.data(of: device)
        data["name_by_user"] = name ?? data["name_by_user"]
        data["area_id"] = area ?? data["area_id"]
        model.setData(data, of: device)
    }

    @Test func theDevicesAreThoseOfTheEntryTheFlowMade() async throws {
        let model = await model()
        #expect(model.isRead)
        #expect(model.devices.map(\.id) == ["bridge", "lamp"])
        let bridge = try #require(model.devices.first)
        #expect(model.fields(for: bridge).map(\.name) == ["name_by_user", "area_id"])
        #expect(model.data(of: bridge) == ["name_by_user": "Bridge", "area_id": "hallway"])
    }

    @Test func aFlowThatMadeNoEntryHasNone() async {
        var reads = 0
        server.onRead = { reads += 1 }
        let model = await model(entryId: nil)
        #expect(model.isRead)
        #expect(model.devices.isEmpty)
        #expect(reads == 0)
    }

    /// An integration goes on adding devices once its flow is over.
    @Test func theDevicesAreReadAgainWhenTheServersChange() async {
        let server = server
        let all = server.devices
        server.devices = []
        var reads = 0
        server.onRead = {
            reads += 1
            if reads == 2 {
                server.devices = all
            }
        }
        let model = await model(events: [["event_type": "device_registry_updated"]])
        #expect(reads == 2)
        #expect(model.devices.count == 2)
    }

    @Test func nothingIsSentForWhatIsLeftAsItWas() async throws {
        let model = await model()
        try edit("bridge", name: "Bridge ", in: model)
        #expect(await model.save(words) == nil)
        #expect(server.requests.isEmpty)
    }

    @Test func whatIsChangedIsSentAndTheEntitiesGetTheIdsThatGoWithIt() async throws {
        let model = await model()
        try edit("lamp", name: "Reading lamp", in: model)
        #expect(await model.save(words) == nil)
        #expect(server.requests == [
            .updateDevice(deviceId: "lamp", changes: ["name_by_user": "Reading lamp"]),
            .automaticEntityIds(entityIds: ["light.lamp", "sensor.lamp_power"]),
            .updateEntity(entityId: "light.lamp", changes: ["new_entity_id": "light.reading_lamp"]),
        ])
        #expect(!model.isSaving)
    }

    /// Only what the user changed is theirs: the name can be given by somebody else meanwhile.
    @Test func whatTheServerChangedMeanwhileIsKept() async throws {
        let model = await model()
        #expect(!model.hasChanges)
        try edit("bridge", area: "attic", in: model)
        #expect(model.hasChanges)

        server.devices = [["id": "bridge", "name": "Hue hub", "area_id": "hallway", "config_entries": ["hue"]]]
        await model.follow()
        let bridge = try #require(model.devices.first)
        #expect(model.data(of: bridge) == ["name_by_user": "Hue hub", "area_id": "attic"])
        #expect(await model.save(words) == nil)
        #expect(server.requests.first == .updateDevice(deviceId: "bridge", changes: ["area_id": "attic"]))
    }

    @Test func whatIsPutBackIsNoChange() async throws {
        let model = await model()
        try edit("lamp", name: "Reading lamp", in: model)
        try edit("lamp", name: "Lamp", in: model)
        #expect(!model.hasChanges)
    }

    /// The names are saved then, and the entities keep the ids they had.
    @Test(arguments: [true, false])
    func idsThatCannotBeRenewedAreSaid(areEntitiesRead: Bool) async throws {
        if areEntitiesRead {
            server.refusals = ["config/entity_registry/get_automatic_entity_ids": "Not now"]
        } else {
            server.entities = nil
        }
        let model = await model()
        try edit("lamp", name: "Reading lamp", in: model)
        #expect(await model.save(words) == "Error updating entity: \(areEntitiesRead ? "Not now" : "Not read")")
    }

    @Test func whatIsEmptiedIsTakenAway() async throws {
        let model = await model()
        try edit("bridge", name: "", area: .null, in: model)
        #expect(await model.save(words) == nil)
        // It has no entities, which would get other ids.
        #expect(server.requests == [
            .updateDevice(deviceId: "bridge", changes: ["name_by_user": .null, "area_id": .null]),
        ])
    }

    @Test func whatTheServerRefusesIsSaidAndTheRestIsDone() async throws {
        server.refusals = [
            "config/device_registry/update": "No such area",
            "config/entity_registry/update": "Taken",
        ]
        let model = await model()
        try edit("bridge", area: "nowhere", in: model)
        try edit("lamp", area: "nowhere", in: model)
        #expect(await model.save(words) == """
        Error updating device: No such area
        Error updating device: No such area
        Error updating entity: Taken
        """)
    }

    @Test func aHostWithoutRegistriesHasNoDevicesToName() async {
        let model = DataEntryFlowDevicesModel(host: DashboardPanelsPreviewHost(), entryId: "hue")
        #expect(model.isRead)
        await model.follow()
        #expect(model.devices.isEmpty)
    }

    @Test func aHostWithRegistriesHasThoseOfTheEntry() async {
        let model = DataEntryFlowDevicesModel(host: DashboardRegistriesPreviewHost(), entryId: "hue")
        #expect(!model.isRead)
        await model.follow()
        #expect(model.devices.map(\.id) == ["hue_bridge", "ceiling_light", "floor_lamp"])
    }
}
