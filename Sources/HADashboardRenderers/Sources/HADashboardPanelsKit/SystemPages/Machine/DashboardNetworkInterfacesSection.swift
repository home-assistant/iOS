import HADashboardUIKit
import SwiftUI

/// The network interfaces the Supervisor manages (`supervisor-network`): a row for each, where
/// the frontend has a tab, with the network it is on and its addresses, pushing its settings.
struct DashboardNetworkInterfacesSection<Host: DashboardSystemPagesHost>: View {
    @Environment(\.dashboardSystemPagesStrings) private var pagesStrings
    @ObservedObject private var host: Host
    private let interfaces: [SupervisorNetworkInterface]
    private let onSaved: () async -> Void

    init(host: Host, interfaces: [SupervisorNetworkInterface], onSaved: @escaping () async -> Void) {
        self.host = host
        self.interfaces = interfaces
        self.onSaved = onSaved
    }

    private var strings: SystemPagesMachineStrings {
        pagesStrings.machine
    }

    var body: some View {
        Section(strings.interfacesTitle) {
            ForEach(interfaces) { interface in
                NavigationLink {
                    DashboardNetworkInterfacePage(host: host, interface: interface, onSaved: onSaved)
                        .modifier(host.surroundings())
                } label: {
                    Label {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(interface.name)
                            if let summary = summary(of: interface) {
                                Text(summary)
                                    .haFont(.footnote)
                                    .haTextStyle(.secondary)
                            }
                        }
                    } icon: {
                        MaterialDesignIconsImage(
                            icon: interface.type == .wireless ? .wifiIcon : .ethernetIcon,
                            size: 24
                        )
                    }
                }
            }
        }
    }

    /// The Wi-Fi network an interface is on, then its addresses.
    private func summary(of interface: SupervisorNetworkInterface) -> String? {
        var parts: [String] = []
        if let ssid = interface.wifi?.ssid {
            parts.append(strings.interfaceConnectedTo(ssid))
        }
        parts += SupervisorIPVersion.allCases.flatMap { interface[$0]?.addresses ?? [] }
        return parts.isEmpty ? nil : parts.joined(separator: " · ")
    }
}

#Preview {
    NavigationStack {
        List {
            DashboardNetworkInterfacesSection(
                host: SystemPagesMachineFixtures.host(),
                interfaces: SupervisorNetworkInterface.interfaces(of: SystemPagesMachineFixtures.supervisorNetwork),
                onSaved: {}
            )
        }
    }
}
