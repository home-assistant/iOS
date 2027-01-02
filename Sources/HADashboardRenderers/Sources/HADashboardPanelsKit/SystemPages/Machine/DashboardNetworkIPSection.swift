import HADashboardUIKit
import SwiftUI

/// How an interface is configured for one IP version (`_renderIPConfiguration` of
/// `supervisor-network`): automatic, static or disabled, and unless disabled its addresses (an
/// IPv4 one with its netmask, an IPv6 one with its prefix), its gateway and its name servers,
/// which the frontend's list of DNS services can add to. Automatic, the addresses and the gateway
/// are shown and cannot be changed.
struct DashboardNetworkIPSection: View {
    @Environment(\.dashboardSystemPagesStrings) private var pagesStrings
    let version: SupervisorIPVersion
    @Binding var configuration: SupervisorIPConfiguration
    /// Changes when the values were replaced from outside, to draw the fields again.
    let revision: Int

    private var strings: SystemPagesMachineStrings {
        pagesStrings.machine
    }

    private var isAutomatic: Bool {
        configuration.method == .auto
    }

    var body: some View {
        Section(version.title) {
            HARadioGroup(
                label: nil,
                options: [
                    HAChoiceOption(id: SupervisorIPMethod.auto, label: strings.interfaceAuto),
                    HAChoiceOption(id: SupervisorIPMethod.static, label: strings.interfaceStatic),
                    HAChoiceOption(id: SupervisorIPMethod.disabled, label: strings.interfaceDisabled),
                ],
                selection: Binding(
                    get: { configuration.method },
                    set: { newValue in
                        if let newValue, newValue != configuration.method {
                            configuration.method = newValue
                        }
                    }
                )
            )
            if configuration.method == .static || configuration.method == .auto {
                ForEach(Array(configuration.addresses.enumerated()), id: \.offset) { index, address in
                    addressRow(index, address)
                }
                if !isAutomatic {
                    Button {
                        configuration.addresses.append(version.newAddress)
                    } label: {
                        Label(strings.interfaceAddAddress, systemSymbol: .plus)
                    }
                }
                DashboardMachineDraftInput(
                    label: strings.interfaceGateway,
                    value: configuration.gateway ?? "",
                    isDisabled: isAutomatic
                ) { newValue in
                    configuration.gateway = newValue
                }
                .id("gateway-\(revision)")
                ForEach(Array(shownNameservers.enumerated()), id: \.offset) { index, nameserver in
                    nameserverRow(index, nameserver)
                }
                Menu {
                    ForEach(SupervisorPredefinedDNS.services(for: version), id: \.name) { service in
                        Button(service.name) {
                            configuration.nameservers.append(contentsOf: service.addresses)
                        }
                    }
                    Button(strings.interfaceCustomDNS) {
                        configuration.nameservers.append("")
                    }
                } label: {
                    Label(strings.interfaceAddDNSServer, systemSymbol: .plus)
                }
            }
        }
    }

    /// The name servers, with an empty field when there is none: one is always shown.
    private var shownNameservers: [String] {
        configuration.nameservers.isEmpty ? [""] : configuration.nameservers
    }

    private func addressRow(_ index: Int, _ address: String) -> some View {
        let parsed = SupervisorNetworkAddress.parse(address)
        return HStack(alignment: .top, spacing: 8) {
            DashboardMachineDraftInput(
                label: strings.interfaceIP,
                value: parsed.ip,
                isDisabled: isAutomatic
            ) { newValue in
                // An address typed with its prefix brings its own netmask.
                let typed = SupervisorNetworkAddress.parse(newValue)
                let old = SupervisorNetworkAddress.parse(configuration.addresses[index])
                configuration.addresses[index] = version == .ipv4
                    ? SupervisorNetworkAddress.format(ip: typed.ip, mask: typed.mask ?? old.mask ?? "")
                    : "\(typed.ip)/\(typed.prefix ?? old.prefix ?? "")"
            }
            if version == .ipv6 {
                DashboardMachineDraftInput(
                    label: strings.interfacePrefix,
                    value: parsed.prefix ?? "",
                    type: .number,
                    isDisabled: isAutomatic
                ) { newValue in
                    let ip = SupervisorNetworkAddress.parse(configuration.addresses[index]).ip
                    configuration.addresses[index] = "\(ip)/\(newValue)"
                }
            } else {
                DashboardMachineDraftInput(
                    label: strings.interfaceNetmask,
                    value: parsed.mask ?? "",
                    isDisabled: isAutomatic
                ) { newValue in
                    let ip = SupervisorNetworkAddress.parse(configuration.addresses[index]).ip
                    configuration.addresses[index] = SupervisorNetworkAddress.format(ip: ip, mask: newValue)
                }
            }
            if configuration.addresses.count > 1, !isAutomatic {
                deleteButton {
                    configuration.addresses.remove(at: index)
                }
            }
        }
        .id("address-\(index)-\(configuration.addresses.count)-\(revision)")
    }

    private func nameserverRow(_ index: Int, _ nameserver: String) -> some View {
        let service = SupervisorPredefinedDNS.name(of: nameserver, version: version).map { " - \($0)" } ?? ""
        return HStack(alignment: .top, spacing: 8) {
            DashboardMachineDraftInput(label: strings.interfaceDNSServer + service, value: nameserver) { newValue in
                if configuration.nameservers.indices.contains(index) {
                    configuration.nameservers[index] = newValue
                } else {
                    configuration.nameservers.append(newValue)
                }
            }
            if configuration.nameservers.count > 1 {
                deleteButton {
                    configuration.nameservers.remove(at: index)
                }
            }
        }
        .id("nameserver-\(index)-\(configuration.nameservers.count)-\(revision)")
    }

    private func deleteButton(_ action: @escaping () -> Void) -> some View {
        Button(role: .destructive, action: action) {
            Image(systemSymbol: .trash)
                .frame(minHeight: 44)
        }
        .buttonStyle(.haBorderless)
        .accessibilityLabel(Text(strings.delete))
    }
}

#Preview {
    List {
        DashboardNetworkIPSection(
            version: .ipv4,
            configuration: .constant(SupervisorIPConfiguration(
                method: .static,
                addresses: ["192.0.2.10/24"],
                gateway: "192.0.2.1",
                nameservers: ["1.1.1.1", "192.0.2.1"]
            )),
            revision: 0
        )
    }
}
