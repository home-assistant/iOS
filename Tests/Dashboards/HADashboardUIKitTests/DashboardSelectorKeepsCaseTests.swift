import Foundation
@testable import HADashboardUIKit
import Testing

/// A username, an id, an address or a password is taken as typed: the keyboard neither
/// capitalises nor corrects it, which a server that tells `Anne` from `anne` would refuse.
struct DashboardSelectorKeepsCaseTests {
    @Test func aPlainTextIsCapitalisedAsASentence() {
        #expect(!DashboardSelectorView.keepsCase(HADashboardTextSelector()))
        #expect(!DashboardSelectorView.keepsCase(HADashboardTextSelector(type: .text)))
        #expect(!DashboardSelectorView.keepsCase(HADashboardTextSelector(autocomplete: "name")))
    }

    @Test func addressesAndPasswordsAreKeptAsTyped() {
        #expect(DashboardSelectorView.keepsCase(HADashboardTextSelector(type: .url)))
        #expect(DashboardSelectorView.keepsCase(HADashboardTextSelector(type: .email)))
        #expect(DashboardSelectorView.keepsCase(HADashboardTextSelector(type: .password)))
    }

    @Test func usernamesAndIdsAreKeptAsTyped() {
        #expect(DashboardSelectorView.keepsCase(HADashboardTextSelector(autocomplete: "username")))
        #expect(DashboardSelectorView.keepsCase(HADashboardTextSelector(autocomplete: "off")))
        #expect(DashboardSelectorView.keepsCase(HADashboardTextSelector(autocomplete: "new-password")))
    }
}
