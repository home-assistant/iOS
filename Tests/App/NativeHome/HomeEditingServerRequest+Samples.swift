import Foundation
import HADashboardKit
@testable import HomeAssistant
@testable import Shared

extension HomeEditingServerRequest {
    /// One of every request the editors around the home dashboard send.
    static var samples: [HomeEditingServerRequest] {
        [
            .systemData(.home), .systemData(.security), .systemData(.core), .panels,
            .dashboardConfiguration(urlPath: "my-home"), .dashboardConfiguration(urlPath: "lovelace"), .appPanels,
            .saveSystemData(.home, [
                "favorite_entities": ["light.desk"],
                "shortcuts": [["type": "summary", "key": "light", "hidden": true]],
            ]),
            .saveSystemData(.security, ["hidden": ["lock.front_door"]]),
        ]
    }

    /// What the kit can say that the editors never do: it is not the intent's to send.
    static var unsentSamples: [HomeEditingServerRequest] {
        [.saveSystemData(.core, ["default_panel": "lovelace"])]
    }

    /// The fields the request is sent with, as they are handed to its App Intent.
    var sentFields: [String: Any]? {
        data.jsonText?.data(using: .utf8).flatMap { try? JSONSerialization.jsonObject(with: $0) as? [String: Any] }
    }
}
