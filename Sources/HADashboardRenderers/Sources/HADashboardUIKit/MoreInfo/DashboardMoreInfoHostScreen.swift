import SwiftUI

/// A page of the server's settings the host draws (a device's, an area's, an integration's),
/// pushed onto an entity's details: a row of the details that leads to one shows it over them,
/// with a way back, rather than under the sheet they are in.
struct DashboardMoreInfoHostScreen: View {
    @Environment(\.dashboardConfigDestination) private var destination

    let address: String

    var body: some View {
        destination(address)
    }
}

#Preview {
    NavigationStack {
        DashboardMoreInfoHostScreen(address: "/config/devices/device/abc")
            .environment(\.dashboardConfigDestination, DashboardConfigDestination { path in
                AnyView(Text(verbatim: path).navigationTitle(Text(verbatim: "Device")))
            })
    }
}
