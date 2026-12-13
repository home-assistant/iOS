import Foundation
@testable import Shared

extension ServerAlert {
    /// An alert dated at noon UTC, so its date reads the same in every time zone a test runs in.
    static func sample(
        id: String,
        message: String = "Update Home Assistant Core as soon as possible to address a security vulnerability.",
        day: Int = 11
    ) -> ServerAlert {
        ServerAlert(
            id: id,
            date: DateComponents(
                calendar: Calendar(identifier: .gregorian),
                timeZone: TimeZone(identifier: "UTC"),
                year: 2026,
                month: 12,
                day: day,
                hour: 12
            ).date!,
            url: URL(string: "https://alerts.home-assistant.io/alerts/\(id)/")!,
            message: message,
            adminOnly: true,
            ios: .init(min: nil, max: nil),
            core: .init(min: nil, max: nil)
        )
    }
}
