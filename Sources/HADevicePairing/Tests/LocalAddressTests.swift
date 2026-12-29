@testable import HADevicePairing
import Testing

struct LocalAddressTests {
    @Test(arguments: ["10.0.0.1", "172.16.0.1", "172.31.255.1", "192.168.1.1", "169.254.1.1", "fd12::1"])
    func isOnALocalNetwork(address: String) {
        #expect(LocalAddress.isLocal(address))
    }

    @Test(arguments: ["11.0.0.1", "172.15.0.1", "192.169.0.1", "127.0.0.1", "::1", "2a00::1", "home.local", ""])
    func isNot(address: String) {
        #expect(!LocalAddress.isLocal(address))
    }

    @Test func aSelfAssignedAddressIsOnlyALastResort() {
        #expect(LocalAddress.ordered(["169.254.1.1", "192.168.1.1", "fd12::1"]) == ["192.168.1.1", "fd12::1"])
        #expect(LocalAddress.ordered(["169.254.1.1"]) == ["169.254.1.1"])
    }
}
