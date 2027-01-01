import HADashboardUIKit
import SwiftUI

/// The page a row of the settings pushes: the one the host draws for the row's address
/// (``SwiftUICore/EnvironmentValues/dashboardConfigDestination``), which is how a list reaches the
/// page that can change what it shows, else the read-only page the list always pushed.
struct RegistriesDestinationOr<Fallback: View>: View {
    @Environment(\.dashboardConfigDestination) private var destination
    let address: String
    @ViewBuilder let fallback: Fallback

    var body: some View {
        if let page = destination(address) {
            page
        } else {
            fallback
        }
    }
}

#Preview {
    NavigationStack {
        RegistriesDestinationOr(address: RegistriesRoute.labels.address) {
            Text(verbatim: "Labels")
        }
    }
}
