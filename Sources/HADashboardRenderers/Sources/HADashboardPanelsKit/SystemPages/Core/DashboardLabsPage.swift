import HADashboardUIKit
import SwiftUI

/// Home Assistant Labs (`ha-config-labs`), under the system's bar: what the preview features
/// are, then each feature an integration offers with its description, its links and the button
/// that turns it on or off. Turning one on asks first, with the choice of a backup before; turning
/// one off asks first, as the frontend does.
public struct DashboardLabsPage<Host: DashboardSystemPagesHost>: View {
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @Environment(\.dashboardSystemPagesStrings) private var pagesStrings
    @Environment(\.locale) private var locale
    @ObservedObject private var host: Host
    /// The feature a link names (`?domain=&preview_feature=`), scrolled to.
    private let linked: String?
    @State private var state = DashboardSystemLoadState<[LabPreviewFeature]>.loading
    @State private var words: [String: String] = [:]
    @State private var enabling: LabPreviewFeature?
    @State private var disabling: LabPreviewFeature?
    /// The feature being turned on or off, while the server works (and backs up).
    @State private var working: String?
    @State private var failure: String?

    public init(host: Host, query: SystemPagesQuery = SystemPagesQuery()) {
        self.host = host
        self.linked = query["domain"].flatMap { domain in query["preview_feature"].map { "\(domain).\($0)" } }
    }

    private var strings: SystemPagesCoreStrings {
        pagesStrings.core
    }

    public var body: some View {
        Group {
            switch state {
            case let .loaded(features):
                list(features)
            case .loading:
                DashboardSystemLoadingView(failure: nil)
            case let .failed(message):
                DashboardSystemLoadingView(failure: .some(message))
            }
        }
        .navigationTitle(strings.labsTitle)
        .navigationBarTitleDisplayMode(.large)
        .systemPagesFailureAlert($failure)
        .sheet(item: $enabling) { feature in
            NavigationStack {
                DashboardLabsEnableView(
                    host: host,
                    confirmation: word("enable_confirmation", of: feature) ?? strings.labsEnableConfirmation
                ) { createBackup in
                    Task {
                        await set(feature, enabled: true, createBackup: createBackup)
                    }
                }
            }
            .modifier(host.surroundings())
        }
        // `showConfirmationDialog` of `_handleToggle`: destructive, with the frontend's words.
        .alert(strings.labsDisableTitle, isPresented: Binding(get: { disabling != nil }, set: { isPresented in
            if !isPresented {
                disabling = nil
            }
        }), presenting: disabling) { feature in
            Button(strings.labsDisable, role: .destructive) {
                Task {
                    await set(feature, enabled: false, createBackup: nil)
                }
            }
            Button(panelStrings.cancelLabel, role: .cancel) {}
        } message: { feature in
            Text(word("disable_confirmation", of: feature) ?? strings.labsDisableConfirmation)
        }
        .task {
            await load()
        }
    }

    private func list(_ features: [LabPreviewFeature]) -> some View {
        ScrollViewReader { proxy in
            HAInsetList {
                Section {
                    VStack(alignment: .leading, spacing: DesignSystem.Spaces.one) {
                        Text(strings.labsIntroTitle)
                            .haFont(.headline)
                        Text(strings.labsIntroSubtitle)
                            .haFont(.subheadline)
                            .haTextStyle(.secondary)
                        Text(strings.labsIntroDescription)
                            .haFont(.subheadline)
                    }
                    HAAlertView(strings.labsIntroWarning, alertType: .warning)
                        .listRowInsets(EdgeInsets())
                }
                if features.isEmpty {
                    Section {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(strings.labsEmptyTitle)
                                .haFont(.headline)
                            Text(strings.labsEmptyDescription)
                                .haFont(.subheadline)
                                .haTextStyle(.secondary)
                        }
                    }
                }
                ForEach(features) { feature in
                    section(feature)
                        .id(feature.id)
                }
            }
            .refreshable {
                await load()
            }
            .onAppear {
                if let linked {
                    proxy.scrollTo(linked, anchor: .top)
                }
            }
        }
    }

    private func section(_ feature: LabPreviewFeature) -> some View {
        Section {
            Label {
                VStack(alignment: .leading, spacing: 2) {
                    Text(word("name", of: feature) ?? feature.previewFeature)
                        .haFont(.headline)
                    Text(
                        feature.isBuiltIn
                            ? host.context.presenter.integrationName(feature.domain)
                            : "\(host.context.presenter.integrationName(feature.domain)) · "
                            + strings.labsCustomIntegration
                    )
                    .haFont(.footnote)
                    .haTextStyle(.secondary)
                }
            } icon: {
                DashboardIntegrationIcon(domain: feature.domain, size: 28)
            }
            if let description = word("description", of: feature) {
                HAMarkdownText(description)
            }
            link(strings.learnMore, feature.learnMoreURL)
            link(strings.labsProvideFeedback, feature.feedbackURL)
            link(strings.labsReportIssue, feature.reportIssueURL)
            Button(role: feature.isEnabled ? .destructive : nil) {
                if feature.isEnabled {
                    disabling = feature
                } else {
                    enabling = feature
                }
            } label: {
                HStack {
                    Text(feature.isEnabled ? strings.labsDisable : strings.labsEnable)
                    if working == feature.id {
                        Spacer(minLength: 8)
                        ProgressView()
                    }
                }
            }
            .disabled(working != nil)
        }
    }

    @ViewBuilder
    private func link(_ title: String, _ address: String?) -> some View {
        if let url = address.flatMap(URL.init(string:)) {
            Link(destination: url) {
                HStack {
                    Text(title)
                    Spacer(minLength: 8)
                    Image(systemSymbol: .arrowUpRight)
                        .font(.footnote.weight(.semibold))
                        .haTextStyle(.tertiary)
                }
            }
        }
    }

    /// `component.<domain>.preview_features.<feature>.<key>` of the integrations' translations.
    private func word(_ key: String, of feature: LabPreviewFeature) -> String? {
        words["component.\(feature.domain).preview_features.\(feature.previewFeature).\(key)"]
            .flatMap { $0.isEmpty ? nil : $0 }
    }

    private func load() async {
        let language = locale.language.languageCode?.identifier ?? "en"
        if case let .success(value) = await host.systemPages(.previewFeatureTranslations(language: language)) {
            words = (value["resources"]?.objectValue ?? [:]).compactMapValues(\.stringValue)
        }
        switch await host.systemPages(.labFeatures) {
        case let .success(value):
            state = .loaded(LabPreviewFeature.sorted(
                LabPreviewFeature.features(in: value),
                integrationName: host.context.presenter.integrationName
            ))
        case let .failure(error):
            if state.value == nil {
                state = .failed(error.message)
            }
        }
    }

    /// `labsUpdatePreviewFeature`, once confirmed; a backup first makes the server take its time.
    private func set(_ feature: LabPreviewFeature, enabled: Bool, createBackup: Bool?) async {
        working = feature.id
        defer { working = nil }
        let request = SystemPagesServerRequest.updateLabFeature(
            domain: feature.domain,
            previewFeature: feature.previewFeature,
            enabled: enabled,
            createBackup: createBackup
        )
        if case let .failure(error) = await host.systemPages(request) {
            let message = error.message ?? panelStrings.errorLabel
            failure = enabled ? strings.labsEnableFailed(message) : strings.labsDisableFailed(message)
        }
        await load()
    }
}

#Preview {
    NavigationStack {
        DashboardLabsPage(host: DashboardSystemPagesPreviewHost())
    }
}
