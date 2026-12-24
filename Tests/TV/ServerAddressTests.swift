import Foundation
@testable import Shared
import Testing

struct ServerAddressTests {
    private let local = URL(string: "http://192.168.1.2:8123")!
    private let remote = URL(string: "https://remote.example.com")!

    @Test func prefersTheFirstThatAnswers() async {
        let address = ServerAddress(urls: [local, remote], probe: { _ in true })
        let found = await address.resolve()
        #expect(found)
        #expect(address.current == local)
    }

    @Test func goesToTheNextWhenTheFirstDoesNot() async {
        let remote = remote
        let address = ServerAddress(urls: [local, remote], probe: { $0 == remote })
        let found = await address.resolve()
        #expect(found)
        #expect(address.current == remote)
    }

    /// The first address is slower, and still the one to use when it answers in time.
    @Test func givesTheFirstAMomentMore() async {
        let local = local
        let address = ServerAddress(urls: [local, remote], probe: { url in
            if url == local {
                try? await Task.sleep(for: .milliseconds(50))
            }
            return true
        }, grace: .seconds(30))
        await address.resolve()
        #expect(address.current == local)
    }

    @Test func doesNotWaitForAnAddressThatHangs() async {
        let local = local
        let address = ServerAddress(urls: [local, remote], probe: { url in
            if url == local {
                try? await Task.sleep(for: .seconds(600))
                return false
            }
            return true
        }, grace: .milliseconds(10))
        let found = await address.resolve()
        #expect(found)
        #expect(address.current == remote)
    }

    @Test func staysWhereItWasWhenNothingAnswers() async {
        let address = ServerAddress(urls: [local, remote], probe: { _ in false })
        let found = await address.resolve()
        #expect(!found)
        #expect(address.current == local)
    }

    @Test func noAddressIsNone() async {
        let address = ServerAddress(urls: [], probe: { _ in true })
        let found = await address.resolve()
        #expect(!found)
        #expect(address.current == nil)
    }
}
