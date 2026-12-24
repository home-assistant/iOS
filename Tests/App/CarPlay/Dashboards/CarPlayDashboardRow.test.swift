import CarPlay
@testable import HomeAssistant
import Shared
import SharedTesting
import Testing
import UIKit

/// `.sharedState`: the cameras read the servers of `Current`.
@Suite(.sharedState)
@MainActor
struct CarPlayDashboardRowTests {
    private func item(
        _ title: String,
        selection: CarPlayDashboardItem.Selection = .mainAction
    ) -> CarPlayDashboardItem {
        CarPlayDashboardItem(
            id: "1",
            entityId: "light.a",
            icon: .lightbulbIcon,
            color: .red,
            title: title,
            subtitle: "On",
            selection: selection
        )
    }

    @Test func beforeIOS26EachItemIsALine() throws {
        var selected: [String] = []
        let row = CarPlayDashboardRow(
            items: [item("Light")],
            style: .line,
            cameras: CarPlayDashboardCameras(),
            onSelect: { item, completion in
                selected.append(item.title)
                completion()
            }
        )
        let line = try #require(row.listItem as? CPListItem)
        #expect(line.text == "Light")
        #expect(line.accessoryType == .none)

        row.update([item("Heating", selection: .controls)])
        #expect(line.text == "Heating")
        #expect(line.accessoryType == .disclosureIndicator)
        CarPlayTestRows.tap(line)
        #expect(selected == ["Heating"])
        #expect(CarPlayDashboardRow.Style.line.maximumSize == 1)
        #expect(CarPlayDashboardRow.Style.elements.maximumSize > 1)
    }

    @available(iOS 26.0, *)
    @Test func aTapBesideTheItemsSelectsNothing() throws {
        let row = CarPlayDashboardRow(items: [item("Light")], cameras: CarPlayDashboardCameras()) { _, _ in
            Issue.record("Nothing was tapped")
        }
        var completions = 0
        let listItem = try #require(row.listItem as? CPListImageRowItem)
        listItem.listImageRowHandler?(listItem, 9) { completions += 1 }
        #expect(completions == 1)
    }

    @Test func theCarIsAskedAboutVideo() {
        #expect(!CarPlayDashboardCameras().isVideoSupported)
    }
}
