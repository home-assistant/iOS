import HADashboardUIKit
import SwiftUI

extension View {
    /// Tells a notice of an app's page in an alert, with the way to the Supervisor's logs when
    /// the notice offers it.
    func appNotice(_ notice: Binding<AppNotice?>, onLogs: @escaping () -> Void) -> some View {
        modifier(AppNoticeModifier(notice: notice, onLogs: onLogs))
    }
}

private struct AppNoticeModifier: ViewModifier {
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @Environment(\.dashboardAppsStrings) private var strings
    @Binding var notice: AppNotice?
    let onLogs: () -> Void

    func body(content: Content) -> some View {
        content.alert(
            notice?.title ?? "",
            isPresented: Binding(get: { notice != nil }, set: {
                if !$0 {
                    notice = nil
                }
            }),
            presenting: notice
        ) { told in
            if told.offersLogs {
                Button(strings.dashboardActionErrorViewSupervisorLogs, action: onLogs)
            }
            Button(panelStrings.okLabel, role: .cancel) {}
        } message: { told in
            if let text = told.text {
                Text(text)
            }
        }
    }
}
