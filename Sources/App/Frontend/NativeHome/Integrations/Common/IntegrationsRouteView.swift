import HADashboardPanelsKit
import SwiftUI

/// The page at an address of the connectivity list or of an integration's panel
/// (``IntegrationsRoute``): what the app pushes for it, under its own navigation bar.
struct IntegrationsRouteView<Host: DashboardIntegrationsHost>: View {
    private let route: IntegrationsRoute
    @ObservedObject private var host: Host

    init(route: IntegrationsRoute, host: Host) {
        self.route = route
        self.host = host
    }

    var body: some View {
        switch route {
        case .connectivity:
            DashboardConnectivityPage(host: host)
        case let .zha(route):
            ZHARouteView(route: route, host: host)
        case let .zwaveJS(route):
            ZWaveJSRouteView(route: route, host: host)
        case let .matter(route):
            MatterRouteView(route: route, host: host)
        case let .thread(route):
            ThreadRouteView(route: route, host: host)
        case let .bluetooth(route):
            BluetoothRouteView(route: route, host: host)
        case let .mqtt(route):
            MQTTRouteView(route: route, host: host)
        case let .lorawan(route):
            LoRaWANRouteView(route: route, host: host)
        case let .infrared(route):
            InfraredRouteView(route: route, host: host)
        case let .radioFrequency(route):
            RadioFrequencyRouteView(route: route, host: host)
        case let .serial(route):
            SerialRouteView(route: route, host: host)
        case let .modbus(route):
            ModbusRouteView(route: route, host: host)
        }
    }
}

#Preview {
    NavigationStack {
        IntegrationsRouteView(route: .connectivity, host: DashboardPanelsPreviewHost())
    }
}
