import HADashboardUIKit
import SwiftUI

/// How long each integration's setup took (`dialog-integration-startup` with its
/// `integrations-startup-time`), in a sheet's stack: every integration, the slowest first, each
/// leading to its documentation when the server knows where it is.
public struct DashboardIntegrationStartupPage<Host: DashboardSystemPagesHost>: View {
    @Environment(\.dashboardSystemPagesStrings) private var pagesStrings
    @ObservedObject private var host: Host
    @State private var state = DashboardSystemLoadState<[IntegrationStartupTime]>.loading
    @State private var manifests = HADashboardValue.array([])
    /// The server's version, which the documentation's addresses carry.
    @State private var version: String?

    public init(host: Host) {
        self.host = host
    }

    public var body: some View {
        Group {
            switch state {
            case let .loaded(times):
                HAInsetList {
                    ForEach(times) { time in
                        row(time)
                    }
                }
            case .loading:
                DashboardSystemLoadingView(failure: nil)
            case let .failed(message):
                DashboardSystemLoadingView(failure: .some(message))
            }
        }
        .navigationTitle(pagesStrings.core.integrationStartupTime)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                CloseButton()
            }
        }
        .task {
            if case let .success(value) = await host.systemPages(.coreConfig) {
                version = value["version"]?.stringValue
            }
            if case let .success(value) = await host.systemPages(.integrationManifests) {
                manifests = value
            }
            switch await host.systemPages(.integrationSetups) {
            case let .success(value):
                state = .loaded(IntegrationStartupTime.list(from: value))
            case let .failure(error):
                state = .failed(error.message)
            }
        }
    }

    @ViewBuilder
    private func row(_ time: IntegrationStartupTime) -> some View {
        let label = Label {
            LabeledContent(host.context.presenter.integrationName(time.domain), value: time.text ?? "")
        } icon: {
            DashboardIntegrationIcon(domain: time.domain, size: 24)
        }
        let address = time.documentationURL(manifests: manifests, version: version)
        if let url = address.flatMap(URL.init(string:)) {
            Link(destination: url) {
                label
            }
            .haTextTint()
        } else {
            label
        }
    }
}

#Preview {
    NavigationStack {
        DashboardIntegrationStartupPage(host: DashboardSystemPagesPreviewHost())
    }
}
