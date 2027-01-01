import HADashboardUIKit
import SwiftUI

/// A page of a pager, whose cards are transition sources in a namespace of its own.
struct NativeDashboardPagerItem<Page: View>: View {
    @Namespace private var namespace

    let viewId: String
    let sources: NativeDashboardPageSources
    let page: Page

    var body: some View {
        page
            .environment(\.dashboardTransitionNamespace, namespace)
            .onAppear {
                sources.namespaces[viewId] = namespace
            }
    }
}

#Preview {
    NativeDashboardPagerItem(
        viewId: "home",
        sources: NativeDashboardPageSources(shown: "home"),
        page: Color.haPrimary
    )
}
