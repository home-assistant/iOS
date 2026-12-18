import Foundation
@testable import HADashboardRuntime
import SnapshotTesting
import Testing

/// What the dashboards say about each entity of a family house, once the server's registries and
/// wording are in: its name, its state in words, whether it is on and its colour.
///
/// The references do not depend on the device or OS they were recorded on (an iPhone 17 Pro
/// simulator running iOS 27.2). To record, set `SNAPSHOT_TESTING_RECORD=all` in the test scheme's
/// environment, run the tests once, and run them again without it to confirm them.
@MainActor
struct EntityRulesSnapshotTests {
    @Test func everyEntityOfTheHouse() {
        let context = ServerFixtures.context()
        DashboardGenerator().regenerate(context: context, data: ServerFixtures.data, fallbackLanguage: "en")

        let readings = ServerFixtures.states
            .sorted { $0.entityId < $1.entityId }
            .map { EntityReading($0, presenter: context.presenter) }

        assertSnapshot(of: readings, as: .dump)
    }
}
