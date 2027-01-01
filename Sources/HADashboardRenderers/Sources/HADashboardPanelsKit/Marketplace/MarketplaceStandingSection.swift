import HADashboardUIKit
import SwiftUI

/// Where a repository stands, and under it the one thing to do next (`_renderStatus`).
struct MarketplaceStandingSection<Host: DashboardMarketplaceHost>: View {
    @Environment(\.dashboardMarketplaceStrings) private var strings
    let details: MarketplaceRepositoryDetails
    /// What is left to do once it is installed; `nil` while that is not known.
    let nextStep: MarketplaceNextStep?
    let actions: MarketplaceActions<Host>

    private var repository: MarketplaceRepository { details.repository }
    private var standing: MarketplaceRepositoryStanding { MarketplaceRepositoryStanding(repository) }

    var body: some View {
        Section {
            words
            if standing == .upToDate, case let .addResource(resource) = nextStep {
                HACodeText(resource.yaml)
            }
            action
            if let block = MarketplaceInstallBlock(repository) {
                MarketplaceNoticeRow(
                    "\(strings.text(of: block)) \(strings.repositoryEarlierVersionHint)",
                    kind: .warning
                )
            }
        }
    }

    private var words: some View {
        Label {
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.half) {
                Text(title)
                    .haFont(.body.weight(.semibold))
                    .haTextStyle(.primary)
                if let detail {
                    Text(detail)
                        .haFont(.subheadline)
                        .haTextStyle(.secondary)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
        } icon: {
            MaterialDesignIconsImage(
                icon: MaterialDesignIcons(serversideValueNamed: standing.iconName, fallback: .checkCircleIcon),
                size: 24
            )
            .foregroundStyle(color)
            .accessibilityHidden(true)
        }
        .accessibilityElement(children: .combine)
    }

    private var color: Color {
        switch standing {
        case .notInstalled, .updateAvailable: .haPrimary
        case .pendingRestart: .haWarningColor
        case .updateSkipped, .upToDate: .haSuccessColor
        }
    }

    private var title: String {
        switch standing {
        case .notInstalled: strings.standingNotInstalled
        case .updateAvailable: strings.standingUpdateAvailable
        case .pendingRestart: strings.standingPendingRestart
        case .updateSkipped: strings.repositoryStatusUpdateSkipped
        case .upToDate: strings.repositoryVersionInstalled(repository.installedVersion)
        }
    }

    private var detail: String? {
        switch standing {
        case .notInstalled:
            strings.standingAvailable(repository.availableVersion)
        case .updateAvailable:
            strings.repositoryVersionUpdate(repository.installedVersion, repository.availableVersion)
        case .pendingRestart:
            strings.repositoryNextStepRestart(repository.name)
        case .updateSkipped:
            strings.repositoryVersionSkipped(repository.installedVersion, repository.availableVersion)
        case .upToDate:
            nextStep.map(text)
        }
    }

    private func text(of step: MarketplaceNextStep) -> String {
        switch step {
        case .openIntegration: strings.repositoryNextStepIntegrationSetUp(repository.name)
        case .setUpIntegration: strings.repositoryNextStepIntegrationToSetUp(repository.name)
        case .readDocumentation: strings.repositoryNextStepIntegrationWithoutSetUp(repository.name)
        case .addToDashboard: strings.repositoryNextStepPlugin(repository.name)
        case .addResource: strings.dialogInstallLovelaceInstruction
        case .selectTheme: strings.repositoryNextStepTheme(repository.name)
        case .useTemplate: strings.repositoryNextStepTemplate(repository.name)
        }
    }

    @ViewBuilder
    private var action: some View {
        switch standing {
        case .notInstalled:
            button(strings.commonInstall) { actions.install(repository) }
        case .updateAvailable, .updateSkipped:
            button(strings.update) { actions.update(details) }
        case .pendingRestart:
            button(strings.repositoryNextStepRestartButton) { actions.restart() }
        case .upToDate:
            switch nextStep {
            case let .openIntegration(domain):
                button(strings.repositoryNextStepOpenIntegration) { actions.openIntegration(domain) }
            case let .setUpIntegration(domain):
                button(strings.repositoryNextStepSetUp) { actions.setUp(domain) }
            case .selectTheme:
                button(strings.repositoryNextStepOpenProfile) {
                    actions.host.context.perform(.navigate(path: "/profile"))
                }
            case .readDocumentation, .addToDashboard, .addResource, .useTemplate, nil:
                EmptyView()
            }
        }
    }

    private func button(_ title: String, action: @escaping () -> Void) -> some View {
        Button(title, action: action)
            .haFont(.body)
            .foregroundStyle(Color.haPrimary)
    }
}

#Preview {
    let host = DashboardMarketplacePreviewFixtures.host()
    let actions = MarketplaceActions(model: DashboardMarketplaceModel(host: host))
    return HAInsetList {
        MarketplaceStandingSection(
            details: MarketplaceRepositoryDetails(repository: MarketplaceRepository(
                id: "1", name: "Tide Clock", fullName: "a/b", type: .integration, availableVersion: "1.4.0"
            )),
            nextStep: nil,
            actions: actions
        )
        MarketplaceStandingSection(
            details: MarketplaceRepositoryDetails(repository: MarketplaceRepository(
                id: "2", name: "Nordic Night", fullName: "a/b", type: .theme, status: .installed,
                installedVersion: "2.0.0", isInstalled: true
            )),
            nextStep: .selectTheme,
            actions: actions
        )
    }
}
