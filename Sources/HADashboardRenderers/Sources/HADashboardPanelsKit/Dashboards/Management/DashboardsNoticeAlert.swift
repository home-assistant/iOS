import HADashboardUIKit
import SwiftUI

/// Says what went wrong, or what is missing, in an alert of the page.
struct DashboardsNoticeAlert: ViewModifier {
    @Environment(\.dashboardsStrings) private var strings
    @Binding var notice: DashboardsNotice?

    func body(content: Content) -> some View {
        content
            .alert(
                notice?.title ?? "",
                isPresented: Binding(get: { notice != nil }, set: { if !$0 { notice = nil } }),
                presenting: notice
            ) { _ in
                Button(strings.common.ok, role: .cancel) {}
            } message: { notice in
                Text(notice.text)
            }
    }
}
