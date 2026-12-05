import CoreBluetooth
import ObjectiveC

/// A `CBPeripheral` with a chosen name and identifier, for views that list or pick peripherals.
///
/// `CBPeripheral` has no public initializer, so the instance is allocated without one and its name
/// and identifier are kept as associated objects. Instances are kept alive for the rest of the run:
/// Core Bluetooth's own teardown expects a peripheral it created.
final class FakeBluetoothPeripheral: CBPeripheral {
    private static var nameKey: UInt8 = 0
    private static var identifierKey: UInt8 = 0
    private nonisolated(unsafe) static var created: [CBPeripheral] = []

    static func make(name: String?, identifier: UUID = UUID()) -> CBPeripheral {
        // swiftlint:disable:next force_cast
        let peripheral = class_createInstance(FakeBluetoothPeripheral.self, 0) as! FakeBluetoothPeripheral
        objc_setAssociatedObject(peripheral, &nameKey, name, .OBJC_ASSOCIATION_COPY)
        objc_setAssociatedObject(peripheral, &identifierKey, identifier, .OBJC_ASSOCIATION_RETAIN)
        created.append(peripheral)
        return peripheral
    }

    override var name: String? {
        objc_getAssociatedObject(self, &Self.nameKey) as? String
    }

    override var identifier: UUID {
        objc_getAssociatedObject(self, &Self.identifierKey) as? UUID ?? UUID(uuid: UUID_NULL)
    }
}
