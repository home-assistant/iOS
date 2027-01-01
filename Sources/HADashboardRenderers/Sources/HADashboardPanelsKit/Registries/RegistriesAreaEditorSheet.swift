import HADashboardUIKit
import SwiftUI

/// The area editor in a sheet: what an area's page and the home dashboard's "Edit area" open over an
/// area that exists, and what "Create area" opens for a new one.
public struct RegistriesAreaEditorSheet<Host: DashboardRegistriesHost>: View {
    @ObservedObject private var host: Host
    private let areaId: String?
    private let onDone: () -> Void
    private let onCreated: (String) -> Void
    private let onDeleted: () -> Void

    /// - Parameters:
    ///   - areaId: The area to change, `nil` for a new one.
    ///   - onDone: The server took the change.
    ///   - onCreated: The server made the new area, which it calls by this id.
    ///   - onDeleted: The area is gone, for what is behind the sheet to leave.
    public init(
        host: Host,
        areaId: String?,
        onDone: @escaping () -> Void = {},
        onCreated: @escaping (String) -> Void = { _ in },
        onDeleted: @escaping () -> Void = {}
    ) {
        self.host = host
        self.areaId = areaId
        self.onDone = onDone
        self.onCreated = onCreated
        self.onDeleted = onDeleted
    }

    public var body: some View {
        NavigationStack {
            RegistriesAreaEditorPage(
                host: host,
                areaId: areaId,
                onDone: onDone,
                onCreated: onCreated,
                onDeleted: onDeleted
            )
        }
        .modifier(host.surroundings())
    }
}

#Preview("An area") {
    RegistriesAreaEditorSheet(host: DashboardRegistriesPreviewHost(), areaId: "living_room")
        .environmentObject(DashboardConfigPreviewFixtures.context)
}

#Preview("A new area") {
    RegistriesAreaEditorSheet(host: DashboardRegistriesPreviewHost(), areaId: nil)
        .environmentObject(DashboardConfigPreviewFixtures.context)
}
