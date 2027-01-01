import HADashboardUIKit
import SwiftUI

/// The entries the repairs page's menu has for the system information and the integrations'
/// startup times, on a host that answers what they ask; nothing on another.
public struct DashboardRepairsLeftoverButtons<Host: DashboardPanelsHost>: View {
    @Environment(\.dashboardSystemPagesStrings) private var pagesStrings
    @ObservedObject private var host: Host
    @Binding private var shown: DashboardRepairsLeftover?

    public init(host: Host, shown: Binding<DashboardRepairsLeftover?>) {
        self.host = host
        _shown = shown
    }

    public var body: some View {
        if host is any DashboardSystemPagesHost {
            Button {
                shown = .systemInformation
            } label: {
                Label(pagesStrings.core.systemInformation, systemSymbol: .infoCircle)
            }
            Button {
                shown = .integrationStartup
            } label: {
                Label(pagesStrings.core.integrationStartupTime, systemSymbol: .timer)
            }
        }
    }
}

#Preview {
    Menu("Menu") {
        DashboardRepairsLeftoverButtons(host: DashboardSystemPagesPreviewHost(), shown: .constant(nil))
    }
}
