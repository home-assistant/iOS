import HADashboardPanelsKit
import SwiftUI

extension View {
    /// Opens a device while one is set: its page, when an integration set it up, or a sheet with
    /// what the network knows of it.
    func lorawanDevice(
        _ device: Binding<LoRaWANDevice?>,
        model: LoRaWANPanelModel,
        host: some DashboardIntegrationsHost
    ) -> some View {
        modifier(LoRaWANDeviceModifier(device: device, model: model, host: host))
    }
}

private struct LoRaWANDeviceModifier<Host: DashboardIntegrationsHost>: ViewModifier {
    @Binding var device: LoRaWANDevice?
    @ObservedObject var model: LoRaWANPanelModel
    @ObservedObject var host: Host

    @ViewBuilder
    func body(content: Content) -> some View {
        let name = device?.name
        content
            .integrationPush(Binding(
                get: { device?.pageAddress },
                set: {
                    if $0 == nil {
                        device = nil
                    }
                }
            )) { address in
                host.presentUnavailable(name ?? address)
            }
            .sheet(item: Binding(
                get: { device?.pageAddress == nil ? device : nil },
                set: { device = $0 }
            )) { device in
                NavigationStack {
                    LoRaWANDeviceView(host: host, model: model, device: device)
                }
                .modifier(host.surroundings())
            }
    }
}
