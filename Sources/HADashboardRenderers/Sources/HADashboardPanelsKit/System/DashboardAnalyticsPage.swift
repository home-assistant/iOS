import HADashboardUIKit
import SwiftUI

/// The analytics page of Home Assistant's settings (`ha-config-analytics` with `ha-analytics`),
/// drawn the way the app's settings are: a switch for each part of what the server shares, saved
/// as soon as it is switched. Usage and statistics need basic analytics.
public struct DashboardAnalyticsPage<Host: DashboardPanelsHost>: View {
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @ObservedObject private var host: Host
    @State private var state = DashboardSystemLoadState<AnalyticsPreferences>.loading
    @State private var error: String?

    private static var learnMoreURL: URL {
        URL(string: "https://www.home-assistant.io/integrations/analytics/")!
    }

    public init(host: Host) {
        self.host = host
    }

    private var strings: DashboardSystemStrings {
        panelStrings.system
    }

    public var body: some View {
        Group {
            switch state {
            case let .loaded(preferences):
                list(preferences)
            case .loading:
                DashboardSystemLoadingView(failure: nil)
            case let .failed(message):
                DashboardSystemLoadingView(failure: .some(message))
            }
        }
        .navigationTitle(strings.analyticsTitle)
        .navigationBarTitleDisplayMode(.large)
        .alert(
            panelStrings.errorLabel,
            isPresented: Binding(get: { error != nil }, set: {
                if !$0 {
                    error = nil
                }
            }),
            presenting: error
        ) { _ in
            Button(panelStrings.okLabel, role: .cancel) {}
        } message: { message in
            Text(message)
        }
        .task {
            await load()
        }
    }

    private func list(_ preferences: AnalyticsPreferences) -> some View {
        HAInsetList {
            Section {
                ForEach(AnalyticsPreferences.Part.allCases, id: \.self) { part in
                    Toggle(isOn: Binding(
                        get: { preferences[part] },
                        set: { isOn in
                            Task {
                                await save(preferences.setting(part, to: isOn))
                            }
                        }
                    )) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(title(of: part))
                            Text(preferences.canSet(part) ? description(of: part) : strings.analyticsNeedBase)
                                .haFont(.footnote)
                                .haTextStyle(.secondary)
                        }
                    }
                    .disabled(!preferences.canSet(part))
                }
            } header: {
                Text(strings.analyticsHeader)
            } footer: {
                VStack(alignment: .leading, spacing: 8) {
                    Text(strings.analyticsIntro)
                    Link(strings.analyticsLearnMore, destination: Self.learnMoreURL)
                }
            }
        }
    }

    private func title(of part: AnalyticsPreferences.Part) -> String {
        switch part {
        case .base: strings.analyticsBase
        case .usage: strings.analyticsUsage
        case .statistics: strings.analyticsStatistics
        case .diagnostics: strings.analyticsDiagnostics
        }
    }

    private func description(of part: AnalyticsPreferences.Part) -> String {
        switch part {
        case .base: strings.analyticsBaseDescription
        case .usage: strings.analyticsUsageDescription
        case .statistics: strings.analyticsStatisticsDescription
        case .diagnostics: strings.analyticsDiagnosticsDescription
        }
    }

    private func load() async {
        switch await host.system(.analytics) {
        case let .success(value):
            state = .loaded(AnalyticsPreferences(value: value["preferences"]))
        case let .failure(error):
            state = .failed(error.message)
        }
    }

    /// `analytics/preferences`: shown at once, and put back when the server refuses it.
    private func save(_ preferences: AnalyticsPreferences) async {
        let previous = state
        state = .loaded(preferences)
        switch await host.system(.setAnalytics(preferences)) {
        case let .success(value):
            state = .loaded(AnalyticsPreferences(value: value["preferences"]))
        case let .failure(failure):
            state = previous
            error = failure.message ?? panelStrings.errorLabel
        }
    }
}

#Preview {
    NavigationStack {
        DashboardAnalyticsPage(host: DashboardPanelsPreviewHost())
    }
}
