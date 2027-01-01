import HADashboardUIKit
import SwiftUI

/// What `/config/hardware/all` draws: the list of all the hardware the Supervisor sees, or, on a
/// server without a Supervisor, the hardware overview the frontend redirects the address to
/// rather than ask the server for a list it does not have.
struct DashboardSystemHardwareAllRoute<Host: DashboardSystemPagesHost>: View {
    @ObservedObject var host: Host
    /// The page to draw, once the server said whether it runs a Supervisor.
    @State private var route: SystemPagesRoute?

    var body: some View {
        Group {
            switch route {
            case .hardwareAll?:
                DashboardSystemHardwareAllPage(host: host)
            case .some:
                DashboardSystemHardwarePage(host: host)
            case nil:
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .task {
            let hasSupervisor = await SystemPagesComponents.hasSupervisor(host)
            route = SystemPagesRoute.hardwareAll.resolved(hasSupervisor: hasSupervisor)
        }
    }
}

#Preview {
    NavigationStack {
        DashboardSystemHardwareAllRoute(host: DashboardSystemPagesPreviewHost())
    }
}
