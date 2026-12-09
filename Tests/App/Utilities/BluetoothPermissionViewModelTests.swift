import CoreBluetooth
import Foundation
@testable import HomeAssistant
import Testing

/// Whatever Bluetooth answers short of being on, the permission screen is done.
@MainActor
struct BluetoothPermissionViewModelTests {
    private func waitUntil(_ condition: () -> Bool) async {
        let deadline = Date().addingTimeInterval(30)
        while !condition(), Date() < deadline {
            try? await Task.sleep(for: .milliseconds(10))
        }
    }

    @Test(arguments: [CBManagerState.poweredOff, .unauthorized, .unsupported, .resetting, .unknown])
    func anAnswerOtherThanOnDismissesTheScreen(state: CBManagerState) async {
        let sut = BluetoothPermissionViewModel()

        sut.centralManagerDidUpdateState(FakeCentralManager.make(state: state))
        #expect(!sut.shouldDismiss, "the answer is applied on the main queue")

        await waitUntil { sut.shouldDismiss }
        #expect(sut.shouldDismiss)
    }
}
