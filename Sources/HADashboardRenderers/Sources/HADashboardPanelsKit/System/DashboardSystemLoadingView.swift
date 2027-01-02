import HADashboardUIKit
import SwiftUI

/// What a system page shows until what it reads has come: a spinner, or why it could not be read.
public struct DashboardSystemLoadingView: View {
    @Environment(\.dashboardPanelStrings) private var strings
    /// `nil` while loading; what went wrong, once it did.
    let failure: String??

    public init(failure: String??) {
        self.failure = failure
    }

    public var body: some View {
        if let failure {
            HAEmptyStateView(
                icon: .alertCircleOutlineIcon,
                description: failure ?? strings.system.failedToLoad
            ) {}
        } else {
            ProgressView()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}

#Preview {
    DashboardSystemLoadingView(failure: .some(nil))
}
