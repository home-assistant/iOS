import HADashboardUIKit
import SwiftUI

/// The newest of what happened to a device's entities in the last day (the "Activity" card of
/// `ha-config-device-page`), and the way to the activity page about the device.
struct DashboardDeviceActivitySection: View {
    /// How many entries it lists: the rest are on the activity page.
    static let limit = 10

    @EnvironmentObject private var context: DashboardContext
    let deviceId: String
    /// The server's logbook entries, newest first.
    let events: [HADashboardValue]
    let now: Date
    let onOpen: (HADashboardValue) -> Void

    var body: some View {
        Section(context.strings.activity) {
            if events.isEmpty {
                DashboardConfigEmptyRow(text: context.strings.logbookEmpty)
            } else {
                DashboardLogbookDays(events: Array(events.prefix(Self.limit)), now: now, onOpen: onOpen)
                    .listRowInsets(EdgeInsets())
            }
            Button(context.strings.showMore) {
                context.perform(.navigate(path: address(timeZone: context.presenter.timeZone)))
            }
        }
    }

    /// The activity page on this device, from the start of yesterday as the frontend's link has it.
    func address(timeZone: TimeZone) -> String {
        var calendar = Calendar.current
        calendar.timeZone = timeZone
        let yesterday = calendar.date(byAdding: .day, value: -1, to: calendar.startOfDay(for: now))
        return HistoryPageAddress(target: HistoryTarget(deviceIds: [deviceId]), start: yesterday)
            .address(panel: .logbook)
    }
}

#Preview {
    let now = Date()
    return List {
        DashboardDeviceActivitySection(
            deviceId: "ceiling_light",
            events: DashboardPanelsPreviewFixtures.logbook(
                of: ["light.ceiling"],
                in: DateInterval(start: now.addingTimeInterval(-86400), end: now)
            ),
            now: now
        ) { _ in }
    }
    .environmentObject(DashboardConfigPreviewFixtures.context)
}
