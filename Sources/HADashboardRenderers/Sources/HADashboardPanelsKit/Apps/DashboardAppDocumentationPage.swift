import HADashboardUIKit
import SwiftUI

/// An app's documentation (`supervisor-app-documentation-tab`): the Markdown the Supervisor keeps
/// of it, or why it could not be read.
public struct DashboardAppDocumentationPage<Host: DashboardAppsHost>: View {
    @Environment(\.dashboardAppsStrings) private var strings
    @ObservedObject private var host: Host
    private let slug: String
    @State private var content: DashboardSystemLoadState<String> = .loading

    public init(host: Host, slug: String) {
        self.host = host
        self.slug = slug
    }

    public var body: some View {
        Group {
            switch content {
            case .loading:
                DashboardSystemLoadingView(failure: nil)
            case let .failed(message):
                IntegrationPageScroll {
                    HAAlertView(message ?? strings.failedToLoad, alertType: .error)
                }
            case let .loaded(markdown):
                IntegrationPageScroll {
                    HACard {
                        HAMarkdownText(markdown)
                            .padding(DesignSystem.Spaces.two)
                            .textSelection(.enabled)
                    }
                }
            }
        }
        .navigationTitle(strings.panelDocumentation)
        .navigationBarTitleDisplayMode(.inline)
        .task {
            switch await host.apps(.documentation(slug: slug)) {
            case let .success(value):
                content = .loaded(value.stringValue ?? "")
            case let .failure(failure):
                let reason = failure.message ?? "Unknown error, see supervisor logs"
                content = .failed(strings.documentationGetDocumentation(reason))
            }
        }
    }
}

#Preview {
    let host = DashboardAppsPreviewFixtures.host()
    return NavigationStack {
        DashboardAppDocumentationPage(host: host, slug: "core_mosquitto")
    }
    .environmentObject(host.context)
}
