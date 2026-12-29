@testable import Shared
import Testing

struct EntityRegistryEntryFieldTests {
    @Test func fieldsCarryTheServersNames() {
        #expect(EntityRegistryEntryField.allCases.map(\.rawValue) == [
            "area_id", "device_class", "disabled_by", "hidden_by", "icon", "name", "new_entity_id", "options",
            "options_domain",
        ])
    }

    @Test func changesToTheEntrysFieldsAreAllowed() {
        #expect(EntityRegistryEntryField.allows(["name": "Desk", "icon": "mdi:lamp", "area_id": "office"]))
        #expect(EntityRegistryEntryField.allows(["options_domain": "light", "options": ["favorite_colors": [Int]()]]))
        #expect(EntityRegistryEntryField.allows(["options_domain": "cover", "options": [String: Any]()]))
    }

    @Test func anyOtherChangeIsNot() {
        #expect(!EntityRegistryEntryField.allows([:]))
        #expect(!EntityRegistryEntryField.allows(["name": "Desk", "aliases": ["Lamp"]]))
        #expect(!EntityRegistryEntryField.allows(["entity_id": "light.other"]))
        #expect(!EntityRegistryEntryField.allows(["options": ["favorite_colors": [Int]()]]))
        #expect(!EntityRegistryEntryField.allows(["options_domain": "light"]))
        #expect(!EntityRegistryEntryField.allows(["options_domain": "light", "options": [1]]))
    }
}
