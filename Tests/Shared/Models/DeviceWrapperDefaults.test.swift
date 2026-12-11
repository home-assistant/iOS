import Foundation
@testable import Shared
import SharedTesting
import Testing
import UIKit

/// What the device wrapper reports by default, on the simulator the tests run on. The system version
/// reads `Current.isCatalyst`, which other suites flip on the global environment.
@Suite(.isolatedEnvironment { $0.isCatalyst = false })
struct DeviceWrapperDefaultsTests {
    @Test func identityComesFromTheCurrentDevice() {
        let device = DeviceWrapper()
        #expect(device.inspecificModel() == UIDevice.current.model)
        #expect(device.deviceName() == UIDevice.current.name)
        #expect(device.systemName() == UIDevice.current.systemName)
        #expect(device.systemVersion() == UIDevice.current.systemVersion)
        #expect(device.identifierForVendor() == UIDevice.current.identifierForVendor?.uuidString)
        #expect(!device.systemModel().isEmpty)
        #expect(device.isLowPowerMode() == ProcessInfo.processInfo.isLowPowerModeEnabled)
    }

    @Test func volumesReportEveryCapacity() throws {
        let volumes = try #require(DeviceWrapper().volumes())
        #expect(volumes[.volumeTotalCapacityKey].map { $0 > 0 } == true)
        #expect(volumes[.volumeAvailableCapacityForImportantUsageKey] != nil)
    }

    /// The simulator has no battery: it reads as one full battery.
    @Test func theSimulatorHasOneFullBattery() throws {
        let batteries = DeviceWrapper().batteries()
        let battery = try #require(batteries.first)
        #expect(batteries.count == 1)
        #expect(battery.level == 100)
        #expect(battery.state == .full)
    }

    @Test func batteryStatesMapFromUIKit() {
        #expect(DeviceBattery.State(state: .charging) == .charging)
        #expect(DeviceBattery.State(state: .full) == .full)
        #expect(DeviceBattery.State(state: .unplugged) == .unplugged)
        #expect(DeviceBattery.State(state: .unknown) == .full)
    }

    /// The hardware model string, which the Mac reports for its own model identifier.
    @Test func theHardwareModelIsReadFromSysctl() {
        #expect(!DeviceWrapper.sysctlModel().isEmpty)
        #expect(!DeviceWrapper.sysctlModel().contains("\0"))
    }

    /// The center forwards a battery state change to its observers, and only while they are registered.
    @Test func batteryStateChangesReachRegisteredObservers() {
        let center = DeviceWrapperBatteryNotificationCenter()
        let observer = RecordingBatteryObserver()
        center.register(observer: observer)
        let fire = Selector(("notificationDidFire:"))
        let change = Notification(name: UIDevice.batteryStateDidChangeNotification)

        _ = (center as AnyObject).perform(fire, with: change)
        #expect(observer.changes == 1)

        center.unregister(observer: observer)
        _ = (center as AnyObject).perform(fire, with: change)
        #expect(observer.changes == 1)
    }
}
