import HADashboardUIKit
import SwiftUI

/// Something that leads to another page by its address: an editor the host shows over the whole
/// screen (``SwiftUICore/EnvironmentValues/dashboardAutomationEditor``), the page it draws for the address
/// when it draws one (``SwiftUICore/EnvironmentValues/dashboardConfigDestination``), else this
/// slice's own page for it, else a navigation the host is asked for (which says so when the page
/// has no native version). These pages are an administrator's: anyone else is told so by the host.
struct DashboardVoiceLink<Host: DashboardVoiceHost, Label: View>: View {
    @Environment(\.dashboardConfigDestination) private var destination
    @Environment(\.dashboardAutomationEditor) private var openEditor
    @ObservedObject var host: Host
    let address: String
    @ViewBuilder let label: () -> Label

    var body: some View {
        if let page = destination(address) {
            if let openEditor, let route = AutomationsRoute(address: address), route.isEditor {
                Button {
                    openEditor(route)
                } label: {
                    label()
                }
            } else {
                NavigationLink {
                    page
                } label: {
                    label()
                }
            }
        } else if host.context.hass.user?.isAdmin == true, let route = VoiceRoute(address: address) {
            NavigationLink {
                VoiceRouteView(route: route, host: host)
                    .modifier(host.surroundings())
            } label: {
                label()
            }
        } else {
            Button {
                host.context.perform(.navigate(path: address))
            } label: {
                label()
            }
        }
    }
}

#Preview {
    NavigationStack {
        DashboardVoiceLink(host: DashboardVoicePreviewHost(), address: "/config/voice-assistants/assist/devices") {
            Text(verbatim: "Assist devices")
        }
    }
}
