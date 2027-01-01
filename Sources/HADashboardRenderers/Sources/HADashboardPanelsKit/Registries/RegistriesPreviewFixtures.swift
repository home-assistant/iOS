import Foundation
import HADashboardUIKit
import SwiftUI

/// What ``DashboardRegistriesPreviewHost`` answers the editors with: each family of requests has
/// its own answers (`RegistriesPreviewFixtures+Helpers` and its like), and a change answers `null`,
/// but for a new area, which the server names after what it is called.
public enum RegistriesPreviewFixtures {
    public static func answer(_ request: RegistriesServerRequest) -> HADashboardValue {
        if case let .createArea(values) = request {
            let name = values["name"]?.stringValue ?? ""
            return .object(["area_id": .string(name.lowercased().replacingOccurrences(of: " ", with: "_"))])
        }
        return helpersAnswer(request) ?? devicesAnswer(request) ?? entriesAnswer(request) ?? entitiesAnswer(request)
            ?? .null
    }
}
