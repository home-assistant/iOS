import Shared
import SwiftUI

/// What stands where a page of the server's would be while the app has no native version of it:
/// its name, and that it is not available yet. Nothing else is shown in its place.
struct NativeHomeUnavailablePageView: View {
    /// What the page is called.
    let title: String
    let message: String

    var body: some View {
        HAEmptyStateView(icon: .hammerWrenchIcon, heading: L10n.NativeHome.Unsupported.title, description: message)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(FrontendColors.primaryBackgroundColor.color.ignoresSafeArea())
            .accessibilityElement(children: .combine)
            .accessibilityLabel("\(title). \(L10n.NativeHome.Unsupported.title). \(message)")
    }
}

#Preview {
    NavigationStack {
        NativeHomeUnavailablePageView(title: "Energy", message: "This page has no native version yet.")
            .navigationTitle(Text(verbatim: "Energy"))
    }
}
