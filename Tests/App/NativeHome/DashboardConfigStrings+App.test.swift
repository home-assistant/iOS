import Foundation
import HADashboardPanelsKit
import HADashboardUIKit
@testable import HomeAssistant
@testable import Shared
import Testing

/// The words the settings' registry pages say in the app's language, for what the server sends as
/// a value of its own: an entry's state, a helper's kind, a user's group, why a device is off.
struct DashboardConfigStringsAppTests {
    private let strings = DashboardConfigStrings.app

    @Test func everyEntryStateHelperAndGroupHasItsOwnName() {
        let states = ConfigEntryState.allCases.map(strings.entryState)
        #expect(Set(states).count == ConfigEntryState.allCases.count)
        #expect(strings.entryState(.loaded) == L10n.NativeHome.Config.EntryState.loaded)

        let helpers = HelperDomain.allCases.map(strings.helperType)
        #expect(Set(helpers).count == HelperDomain.allCases.count)
        #expect(strings.helperType(.counter) == L10n.NativeHome.Config.HelperType.counter)

        let groups = ConfigUserGroup.allCases.map(strings.userGroup)
        #expect(Set(groups).count == ConfigUserGroup.allCases.count)
        #expect(strings.userGroup(.admin) == L10n.NativeHome.Config.UserGroup.admin)
    }

    @Test func aListIsSortedAndGroupedByANamedColumn() {
        #expect(strings.sortBy(strings.columnAvailability) == L10n.NativeHome.Config.sortBy("Availability"))
        #expect(strings.groupBy(strings.columnVisibility) == L10n.NativeHome.Config.groupBy("Visibility"))
    }

    @Test func aDisabledDeviceOrServiceSaysWhoDisabledIt() {
        for cause in RegistryDisabler.allCases {
            #expect(!strings.deviceDisabledBy(true, cause).isEmpty)
            #expect(strings.deviceDisabledBy(true, cause) != strings.deviceDisabledBy(false, cause))
        }
        #expect(strings.deviceDisabledBy(false, .user) == L10n.NativeHome.Config.DeviceDisabledBy.device(
            L10n.NativeHome.Config.DeviceDisabledBy.Cause.user
        ))
    }

    @Test(arguments: [ConfigEntryState?.none] + ConfigEntryState.allCases.map(Optional.some))
    func theEntriesNeedingAttentionAreCountedAsTheFrontendCountsThem(state: ConfigEntryState?) {
        let one = strings.entriesAttention(1, 1, state)
        let all = strings.entriesAttention(2, 2, state)
        let someOfThem = strings.entriesAttention(1, 2, state)
        let several = strings.entriesAttention(2, 3, state)
        #expect(Set([one, all, someOfThem]).count == 3)
        #expect(all.contains("2"))
        #expect(several.contains("3"))
    }

    @Test func anEmptyListOfAutomationsGivesAnExampleWithTheUsersName() {
        #expect(strings.automationsEmptyExample("Kim") == L10n.NativeHome.Config.automationsEmptyExample("Kim"))
        #expect(strings.automationsEmptyExample("Kim").contains("Kim"))
    }
}
