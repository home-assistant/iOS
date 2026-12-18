@testable import HAVocabulary
import SnapshotTesting
import Testing

/// The whole vocabulary written out. A value that changes, or one that is added or removed, changes
/// a reference in `__Snapshots__`, where review sees it.
struct VocabularySnapshotTests {
    @Test func everyDomain() {
        assertSnapshot(of: VocabularyTable.names(Domain.self), as: .lines)
    }

    @Test func everyService() {
        assertSnapshot(of: VocabularyTable.names(Service.self), as: .lines)
    }

    @Test func everyDeviceClass() {
        assertSnapshot(of: VocabularyTable.names(DeviceClass.self), as: .lines)
    }

    @Test func everyStateAndHvacMode() {
        let text = [VocabularyTable.names(Domain.State.self), VocabularyTable.names(ClimateHvacMode.self)]
        assertSnapshot(of: text.joined(separator: "\n\n"), as: .lines)
    }

    @Test func everyFeatureFlag() {
        let tables = [
            VocabularyTable.bits(CalendarEntityFeature.self),
            VocabularyTable.bits(CoverFeature.self),
            VocabularyTable.bits(FanFeature.self),
            VocabularyTable.bits(HumidifierFeature.self),
            VocabularyTable.bits(LawnMowerFeature.self),
            VocabularyTable.bits(LightFeature.self),
            VocabularyTable.bits(MediaPlayerFeature.self),
            VocabularyTable.bits(TodoListFeature.self),
            VocabularyTable.bits(VacuumFeature.self),
            VocabularyTable.bits(ValveFeature.self),
            VocabularyTable.bits(WaterHeaterFeature.self),
        ]
        assertSnapshot(of: tables.joined(separator: "\n\n"), as: .lines)
    }

    @Test func aThermostatReadFromItsAttributes() {
        assertSnapshot(of: ClimateControlState(state: "heat", attributes: ClimateFixtures.thermostat), as: .dump)
    }
}
