#if os(iOS)
import Foundation
import HADashboardPanelsKit
@testable import HomeAssistant
import Testing

/// What the add Matter device dialog does between its steps, by the rules of the frontend's
/// `dialog-matter-add-device`.
@MainActor
struct MatterAddDeviceModelTests {
    private static let devices = "device_registry_updated"
    private static let entities = "entity_registry_updated"

    /// A dialog that is open: it knows what the registries had and listens to them.
    private func open(_ host: MatterAddDeviceHost) async -> (MatterAddDeviceModel, [Task<Void, Never>]) {
        let model = MatterAddDeviceModel(host: host)
        model.addingFailed = "Failed to add the device"
        let watching = [
            Task { await model.watchDevices() },
            Task { await model.watchEntities() },
        ]
        await waitUntil { host.listenerCount(Self.devices) == 1 && host.listenerCount(Self.entities) == 1 }
        // The registries were read once the first question after them is answered.
        for _ in 0 ..< 20 {
            await Task.yield()
        }
        return (model, watching)
    }

    @discardableResult
    private func waitUntil(_ condition: () -> Bool) async -> Bool {
        let deadline = Date().addingTimeInterval(30)
        while !condition() {
            if Date() > deadline { return false }
            try? await Task.sleep(for: .milliseconds(5))
        }
        return true
    }

    private func add(_ name: String = "Sensor", area: String? = nil, to host: MatterAddDeviceHost) {
        host.devices.append(MatterAddDeviceHost.device("new", node: "deviceid_2", name: name, area: area))
    }

    // MARK: With a code

    @Test func aDeviceOfAnotherControllerIsAddedOnTheNetworkAndWaitedFor() async {
        let host = MatterAddDeviceHost()
        let (model, watching) = await open(host)
        defer { watching.forEach { $0.cancel() } }
        model.go(to: .existing)
        model.go(to: .generic)
        model.code = "3497-011-2332"

        await model.addWithCode()

        #expect(host.integrationRequests == [.matter(.commission(code: "3497-011-2332", networkOnly: true))])
        // The server did it, and the registry does not have it yet.
        #expect(model.step == .commissioning)
        add(area: "kitchen", to: host)
        host.fire(Self.devices)
        await #expect(waitUntil { model.step == .deviceAdded })
        #expect(model.name == "Sensor")
        #expect(model.areaId == "kitchen")
        #expect(!model.hasChanges)
    }

    @Test func aCodeTheServerRefusesGoesBackToItsStepWithTheCode() async {
        let host = MatterAddDeviceHost()
        host.commissionFailure = DashboardPanelError(message: "No")
        let (model, watching) = await open(host)
        defer { watching.forEach { $0.cancel() } }
        model.go(to: .existing)
        model.go(to: .appleHome)
        model.code = "1"
        await model.addWithCode()
        #expect(model.step == .appleHome)
        #expect(model.path.steps == [.main, .existing, .appleHome])
        #expect(model.code == "1")
        #expect(model.error == "Failed to add the device")
        model.goBack(to: 2)
        #expect(model.step == .existing)
        #expect(model.code.isEmpty)
    }

    // MARK: With the system's set-up

    @Test func aNewDeviceIsNamedAsInTheSystemsSetUp() async {
        let host = MatterAddDeviceHost()
        host.datasets = [
            ["dataset_id": "a", "extended_pan_id": "1111", "preferred": false],
            [
                "dataset_id": "b", "extended_pan_id": "2222", "preferred": true,
                "preferred_extended_address": "aabb", "preferred_border_agent_id": "agent",
            ],
        ]
        host.setUp = {
            add(to: host)
            return .success("Hall sensor")
        }
        let (model, watching) = await open(host)
        defer { watching.forEach { $0.cancel() } }
        model.go(to: .new)

        await model.addNew()

        // The system is given the network the server prefers.
        #expect(host.handedOver.count == 1)
        #expect(host.handedOver.first??["active_operational_dataset"]?.stringValue == "0e08")
        #expect(host.handedOver.first??["mac_extended_address"]?.stringValue == "aabb")
        #expect(host.handedOver.first??["extended_pan_id"]?.stringValue == "2222")
        #expect(model.step == .deviceAdded)
        #expect(model.name == "Hall sensor")
        #expect(model.hasChanges)
    }

    @Test func theDeviceIsNotShownWhileTheSystemsSetUpIsUp() async {
        let host = MatterAddDeviceHost()
        let (model, watching) = await open(host)
        defer { watching.forEach { $0.cancel() } }
        var shownEarly = false
        host.whileSettingUp = {
            add(to: host)
            host.fire(Self.devices)
            await waitUntil { model.device != nil }
            shownEarly = model.step == .deviceAdded
        }
        host.setUp = { .success("Hall sensor") }
        model.go(to: .new)
        await model.addNew()
        #expect(!shownEarly)
        #expect(model.step == .deviceAdded)
        #expect(model.name == "Hall sensor")
    }

    @Test func aDeviceThatWasHereBeforeKeepsItsName() async {
        let host = MatterAddDeviceHost()
        host.setUp = {
            // Added again, its node joins the device that shares its serial number.
            host.devices = [MatterAddDeviceHost.device("old", node: "deviceid_9", name: "Old plug")]
            return .success("Another name")
        }
        let (model, watching) = await open(host)
        defer { watching.forEach { $0.cancel() } }
        await model.addNew()
        #expect(model.step == .deviceAdded)
        #expect(model.name == "Old plug")
    }

    @Test func aSetUpThatIsLeftGoesBackAndSaysSo() async {
        let host = MatterAddDeviceHost()
        host.setUp = { .failure(DashboardPanelError(message: nil)) }
        let (model, watching) = await open(host)
        defer { watching.forEach { $0.cancel() } }
        model.go(to: .new)
        await model.addNew()
        #expect(model.step == .main)
        #expect(model.error == "Failed to add the device")
    }

    @Test func aSetUpThatFailsAfterTheDeviceIsHereGoesOn() async {
        let host = MatterAddDeviceHost()
        host.setUp = {
            add(to: host)
            return .failure(DashboardPanelError(message: nil))
        }
        let (model, watching) = await open(host)
        defer { watching.forEach { $0.cancel() } }
        await model.addNew()
        #expect(model.step == .deviceAdded)
        #expect(model.error == nil)
    }

    @Test(arguments: [true, false])
    func aRefusedThreadNetworkIsAskedAbout(goesOn: Bool) async {
        let host = MatterAddDeviceHost()
        host.threadRefusal = "No keychain"
        host.setUp = {
            add(to: host)
            return .success(nil)
        }
        let (model, watching) = await open(host)
        defer { watching.forEach { $0.cancel() } }
        model.go(to: .new)
        await model.addNew()
        #expect(model.threadNetworkError == "No keychain")
        #expect(model.step == .new)
        await model.answerThreadNetworkError(goesOn: goesOn)
        #expect(model.threadNetworkError == nil)
        #expect(model.step == (goesOn ? .deviceAdded : .main))
    }

    @Test func aRegistryThatCouldNotBeReadIsNotAnEmptyOne() async {
        let host = MatterAddDeviceHost()
        host.readsDevices = false
        let (model, watching) = await open(host)
        defer { watching.forEach { $0.cancel() } }
        // Once it can be read, what it has was there before.
        host.readsDevices = true
        host.fire(Self.devices)
        for _ in 0 ..< 50 {
            await Task.yield()
        }
        #expect(model.device == nil)
        #expect(model.step == .main)
        add(to: host)
        host.fire(Self.devices)
        await #expect(waitUntil { model.device?.id == "new" })
    }

    @Test(arguments: [true, false])
    func aDeviceIsNotAddedWhenItIsNotKnownWhatIsHere(isNew: Bool) async {
        let host = MatterAddDeviceHost()
        host.readsDevices = false
        let (model, watching) = await open(host)
        defer { watching.forEach { $0.cancel() } }
        model.go(to: isNew ? .new : .generic)
        model.code = "1"
        await isNew ? model.addNew() : model.addWithCode()
        #expect(host.setUpCount == 0)
        #expect(host.integrationRequests.isEmpty)
        #expect(model.error == "Failed to add the device")
        #expect(model.step == (isNew ? .main : .generic))
        // The next try reads them again.
        host.readsDevices = true
        host.setUp = {
            add(to: host)
            return .success(nil)
        }
        model.go(to: .new)
        await model.addNew()
        #expect(model.step == .deviceAdded)
    }

    /// Going back is possible until the system's set-up is up.
    @Test(arguments: [true, false])
    func aNewDeviceThatIsLeftWhileItIsPreparedIsNotSetUp(whileListing: Bool) async {
        let host = MatterAddDeviceHost()
        host.threadRefusal = "No keychain"
        let (model, watching) = await open(host)
        defer { watching.forEach { $0.cancel() } }
        if whileListing {
            host.whileListingNetworks = { model.goBack(to: 1) }
        } else {
            host.whileHandingOver = { model.goBack(to: 1) }
        }
        model.go(to: .new)
        await model.addNew()
        #expect(model.step == .main)
        #expect(model.threadNetworkError == nil)
        #expect(host.handedOver.count == (whileListing ? 0 : 1))
        #expect(host.setUpCount == 0)
        // It can be started again.
        host.whileListingNetworks = {}
        host.whileHandingOver = {}
        host.threadRefusal = nil
        model.go(to: .new)
        await model.addNew()
        #expect(host.setUpCount == 1)
    }

    @Test func aDialogThatIsClosedWhileItPreparesSetsNothingUp() async {
        let host = MatterAddDeviceHost()
        let (model, watching) = await open(host)
        defer { watching.forEach { $0.cancel() } }
        host.whileListingNetworks = { withUnsafeCurrentTask { $0?.cancel() } }
        model.go(to: .new)
        await Task { await model.addNew() }.value
        #expect(host.handedOver.isEmpty)
        #expect(host.setUpCount == 0)
        host.whileListingNetworks = {}
        await model.addNew()
        #expect(host.setUpCount == 1)
    }

    @Test func aDeviceThatCannotDoItStartsNothing() async {
        let host = MatterAddDeviceHost()
        host.canAddMatterDevices = false
        let (model, watching) = await open(host)
        defer { watching.forEach { $0.cancel() } }
        model.go(to: .new)
        await model.addNew()
        #expect(host.handedOver.isEmpty)
        #expect(model.step == .new)
    }

    // MARK: The added device

    /// An added window sensor, whose entities come after it.
    private func addedSensor() async -> (MatterAddDeviceHost, MatterAddDeviceModel, [Task<Void, Never>]) {
        let host = MatterAddDeviceHost()
        host.setUp = {
            add(to: host)
            return .success(nil)
        }
        host.entries = [
            "binary_sensor.sensor_battery": .object([
                "entity_id": "binary_sensor.sensor_battery", "original_device_class": "update",
            ]),
            "binary_sensor.sensor_door": .object([
                "entity_id": "binary_sensor.sensor_door", "original_device_class": "door",
            ]),
        ]
        let (model, watching) = await open(host)
        await model.addNew()
        #expect(model.mainEntity == nil)
        host.entities += [
            MatterAddDeviceHost.entity("binary_sensor.sensor_low", device: "new", category: "diagnostic"),
            MatterAddDeviceHost.entity("binary_sensor.sensor_battery", device: "new"),
            MatterAddDeviceHost.entity("binary_sensor.sensor_door", device: "new"),
        ]
        host.fire(Self.entities)
        await #expect(waitUntil { model.mainEntity != nil })
        return (host, model, watching)
    }

    @Test func theTypeIsAskedOfTheEntityThatHasSeveral() async {
        let (_, model, watching) = await addedSensor()
        defer { watching.forEach { $0.cancel() } }
        #expect(model.mainEntity?.entityId == "binary_sensor.sensor_door")
        #expect(model.deviceClass == "door")
        #expect(model.deviceClasses.related == ["window", "door", "garage_door", "opening"])
        #expect(model.deviceClasses.others.contains("motion"))
        #expect(!model.hasChanges)
        model.deviceClass = "window"
        #expect(model.hasChanges)
    }

    @Test func whatWasSetIsSavedAndTheNewEntitiesFollowTheName() async {
        let (host, model, watching) = await addedSensor()
        defer { watching.forEach { $0.cancel() } }
        host.automaticIds = [
            "binary_sensor.sensor_door": "binary_sensor.bedroom_window",
            "binary_sensor.sensor_battery": .null,
        ]
        let before = host.registryRequests.count
        model.name = "Bedroom window"
        model.areaId = "bedroom"
        model.deviceClass = "window"

        let address = await model.finish(deviceNotSaved: { $0 }, entityNotSaved: { $0 })

        #expect(address == "/config/devices/device/new")
        #expect(Array(host.registryRequests.dropFirst(before)) == [
            .updateDevice(deviceId: "new", changes: ["name_by_user": "Bedroom window", "area_id": "bedroom"]),
            .updateEntity(entityId: "binary_sensor.sensor_door", changes: ["device_class": "window"]),
            .automaticEntityIds(entityIds: [
                "binary_sensor.sensor_low", "binary_sensor.sensor_battery", "binary_sensor.sensor_door",
            ]),
            .updateEntity(
                entityId: "binary_sensor.sensor_door",
                changes: ["new_entity_id": "binary_sensor.bedroom_window"]
            ),
        ])
    }

    @Test func nothingIsSavedForADeviceThatIsLeftAsItIs() async {
        let (host, model, watching) = await addedSensor()
        defer { watching.forEach { $0.cancel() } }
        let before = host.registryRequests.count
        let address = await model.finish(deviceNotSaved: { $0 }, entityNotSaved: { $0 })
        #expect(address == "/config/devices/device/new")
        #expect(host.registryRequests.count == before)
    }

    @Test(arguments: ["device", "entity"])
    func whatCouldNotBeSavedIsSaidAndThePageStays(refused: String) async {
        let (host, model, watching) = await addedSensor()
        defer { watching.forEach { $0.cancel() } }
        host.refusals = [refused: DashboardPanelError(message: "No")]
        model.name = ""
        model.deviceClass = ""
        let address = await model.finish(deviceNotSaved: { "device \($0)" }, entityNotSaved: { "entity \($0)" })
        #expect(address == nil)
        #expect(model.error == "\(refused) No")
        #expect(!model.isSaving)
        #expect(host.registryRequests.contains(.updateDevice(deviceId: "new", changes: ["name_by_user": .null])))
    }
}
#endif
