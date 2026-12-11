import Foundation
@testable import Shared

/// Counts the battery state changes it is told about.
final class RecordingBatteryObserver: DeviceWrapperBatteryNotificationObserver {
    private(set) var changes = 0

    func deviceBatteryStateDidChange(_ center: DeviceWrapperBatteryNotificationCenter) {
        changes += 1
    }
}
