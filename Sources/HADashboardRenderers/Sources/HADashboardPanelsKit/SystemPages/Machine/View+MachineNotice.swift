import SwiftUI

extension View {
    /// Shows a notice in an alert with its title and one button, until it is dismissed: the
    /// frontend's `showAlertDialog`.
    func machineNotice(_ notice: Binding<DashboardMachineNotice?>) -> some View {
        modifier(MachineNoticeAlert(notice: notice))
    }
}

private struct MachineNoticeAlert: ViewModifier {
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @Binding var notice: DashboardMachineNotice?

    func body(content: Content) -> some View {
        content.alert(
            notice?.title ?? panelStrings.errorLabel,
            isPresented: Binding(get: { notice != nil }, set: { isPresented in
                if !isPresented {
                    notice = nil
                }
            }),
            presenting: notice
        ) { _ in
            Button(panelStrings.okLabel, role: .cancel) {}
        } message: { notice in
            if let message = notice.message {
                Text(message)
            }
        }
    }
}
