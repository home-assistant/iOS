import HADashboardUIKit
import SwiftUI

/// Installs, updates or reinstalls a repository, with everything there is to know before third-party
/// code runs (`dialog-marketplace-install`).
struct MarketplaceInstallSheet<Host: DashboardMarketplaceHost>: View {
    @Environment(\.dashboardMarketplaceStrings) private var strings
    @StateObject private var model: MarketplaceInstallModel<Host>

    init(request: MarketplaceInstallRequest, actions: MarketplaceActions<Host>) {
        self._model = StateObject(wrappedValue: MarketplaceInstallModel(request: request, actions: actions))
    }

    var body: some View {
        NavigationStack {
            content
                .navigationTitle(title)
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        CloseButton()
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        if let plan = model.plan {
                            Button(name(of: plan.action)) {
                                Task { await model.install() }
                            }
                            .disabled(!model.canInstall)
                        }
                    }
                }
        }
        .marketplaceGitHubConnection(model.gitHub, host: model.actions.host)
        .task { await model.load() }
        .onAppear { model.isShown = true }
        .onDisappear { model.isShown = false }
    }

    private var title: String {
        if let plan = model.plan {
            return plan.repository.name
        }
        return model.error == nil ? strings.dialogInstallLoading : strings.dialogErrorTitle
    }

    @ViewBuilder
    private var content: some View {
        if let plan = model.plan {
            HAInsetList {
                if let error = model.error {
                    Section {
                        MarketplaceNoticeRow(error, kind: .error)
                    }
                }
                MarketplaceInstallWarnings(plan: plan, isReplacementAccepted: isReplacementAccepted)
                Section {
                    text(intro(of: plan))
                    if plan.needsRestart {
                        text(strings.dialogInstallRestart)
                    }
                    if model.isInstalling {
                        HAProgressBar(value: model.progress)
                    }
                }
                if let resource = model.resource {
                    Section {
                        text(strings.dialogInstallLovelaceInstruction)
                        HACodeText(resource.yaml)
                    }
                }
                if plan.isChoosingVersion {
                    versions(of: plan)
                }
            }
        } else if let error = model.error {
            HAInsetList {
                MarketplaceNoticeRow(error, kind: .error)
                Button(strings.commonRetry) {
                    Task { await model.load() }
                }
                .haFont(.body)
            }
        } else {
            DashboardSystemLoadingView(failure: nil)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    private var isReplacementAccepted: Binding<Bool> {
        Binding(
            get: { model.plan?.isReplacementAccepted ?? false },
            set: { model.plan?.isReplacementAccepted = $0 }
        )
    }

    // MARK: - Versions

    private func versions(of plan: MarketplaceInstallPlan) -> some View {
        Section {
            if model.isReleasesFailure {
                text(strings.dialogInstallReleasesFailed)
                Button(strings.commonRetry) {
                    Task { await model.loadReleases() }
                }
                .haFont(.body)
            } else if let releases = model.releases {
                if releases.isEmpty {
                    text(strings.dialogInstallNoReleases)
                }
                ForEach(releases) { release in
                    MarketplaceReleaseRow(
                        release: release,
                        isInstalled: plan.repository.isInstalled && release.tag == plan.repository.installedVersion,
                        isLatest: release.tag == plan.repository.availableVersion,
                        isSelected: release.tag == plan.selectedVersion
                    ) {
                        model.plan?.select(version: release.tag)
                    }
                    .disabled(model.isInstalling)
                }
            } else {
                ProgressView()
                    .frame(maxWidth: .infinity)
            }
        } header: {
            MarketplaceListHeader(title: strings.dialogInstallRelease)
        } footer: {
            Text(strings.dialogInstallReleaseWarning)
        }
    }

    // MARK: - Words

    private func text(_ text: String) -> some View {
        Text(text)
            .haFont(.body)
            .haTextStyle(.primary)
            .fixedSize(horizontal: false, vertical: true)
    }

    private func name(of action: MarketplaceInstallAction) -> String {
        switch action {
        case .install: strings.commonInstall
        case .update: strings.update
        case .reinstall: strings.repositoryMenuReinstall
        }
    }

    private func intro(of plan: MarketplaceInstallPlan) -> String {
        let repository = plan.repository
        return switch plan.action {
        case .install:
            strings.dialogInstallInstallIntro(repository.name, plan.version)
        case .update:
            strings.dialogInstallUpdateIntro(repository.name, repository.installedVersion, plan.version)
        case .reinstall:
            strings.dialogInstallReinstallIntro(plan.version, repository.name)
        }
    }
}

#Preview {
    let host = DashboardMarketplacePreviewFixtures.host()
    let repository = MarketplaceRepository(id: "sun-extended", name: "Sun", fullName: "a/b", type: .integration)
    return Color.clear.sheet(isPresented: .constant(true)) {
        MarketplaceInstallSheet(
            request: MarketplaceInstallRequest(repository: repository, choosesVersion: true),
            actions: MarketplaceActions(model: DashboardMarketplaceModel(host: host))
        )
    }
}
