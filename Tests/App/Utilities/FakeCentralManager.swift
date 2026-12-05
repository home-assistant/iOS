import CoreBluetooth
import ObjectiveC

/// A `CBCentralManager` reporting a chosen state, for delegates that react to state updates.
///
/// Creating a real central manager asks for Bluetooth permission, so the instance is allocated
/// without an initializer and keeps its state as an associated object. Instances are kept alive for
/// the rest of the run: Core Bluetooth's own teardown expects a manager it set up.
final class FakeCentralManager: CBCentralManager {
    private static var stateKey: UInt8 = 0
    private nonisolated(unsafe) static var created: [CBCentralManager] = []

    static func make(state: CBManagerState) -> CBCentralManager {
        // swiftlint:disable:next force_cast
        let manager = class_createInstance(FakeCentralManager.self, 0) as! FakeCentralManager
        objc_setAssociatedObject(manager, &stateKey, state.rawValue, .OBJC_ASSOCIATION_RETAIN)
        created.append(manager)
        return manager
    }

    override var state: CBManagerState {
        (objc_getAssociatedObject(self, &Self.stateKey) as? Int).flatMap(CBManagerState.init(rawValue:)) ?? .unknown
    }
}
