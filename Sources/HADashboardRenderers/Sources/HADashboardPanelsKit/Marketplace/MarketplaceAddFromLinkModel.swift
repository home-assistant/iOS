import Foundation
import HADashboardUIKit

/// Adds a repository by its address (`dialog-marketplace-custom-repositories.ts`): the server finds
/// out what it holds, and only what it cannot tell is asked.
@MainActor
final class MarketplaceAddFromLinkModel<Host: DashboardMarketplaceHost>: ObservableObject {
    @Published var link = "" {
        didSet {
            // Another link holds something else, it is found out again.
            if link != oldValue {
                detected = nil
                type = .unknown
            }
        }
    }

    /// What it is to be added as; unknown until it was found out or picked.
    @Published var type = MarketplaceRepositoryType.unknown
    /// What the repository might be, once the server could not tell on its own.
    @Published private(set) var detected: [MarketplaceRepositoryType]?
    @Published private(set) var isWaiting = false
    @Published private(set) var isGitHubConnected: Bool
    @Published private(set) var error: String?
    @Published private(set) var isAdded = false

    let model: DashboardMarketplaceModel<Host>
    let gitHub: MarketplaceGitHubConnection<Host>

    init(model: DashboardMarketplaceModel<Host>) {
        self.model = model
        self.gitHub = MarketplaceGitHubConnection(model: model)
        self.isGitHubConnected = model.info?.isGitHubConnected == true
    }

    private var address: String {
        link.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var canAdd: Bool {
        !isWaiting && !address.isEmpty && (detected == nil || type != .unknown)
    }

    /// What to pick from when the type is asked for.
    var types: [MarketplaceRepositoryType] {
        guard let detected else {
            return []
        }
        return detected.count > 1 ? detected : model.types
    }

    /// Adds it, after connecting GitHub where that is needed, so that one press is enough.
    func add(strings: DashboardMarketplaceStrings) async {
        guard !isWaiting else {
            return
        }
        error = nil
        guard isGitHubConnected else {
            // Until the flow is over: another press would start a second one.
            isWaiting = true
            await gitHub.connect(strings: strings) { [weak self] isConnected in
                self?.isWaiting = false
                self?.isGitHubConnected = isConnected
                if isConnected {
                    await self?.send(strings: strings)
                }
            }
            return
        }
        await send(strings: strings)
    }

    private func send(strings: DashboardMarketplaceStrings) async {
        // What was asked for: the form can change while it is found out.
        let address = address
        isWaiting = true
        defer { isWaiting = false }
        var type = type
        if type == .unknown {
            switch await model.host.marketplace(.detect(address: address)) {
            case let .success(answer):
                guard address == self.address else {
                    return
                }
                let types = MarketplaceServerRequest.detectedTypes(from: answer).filter { $0 != .unknown }
                guard types.count == 1 else {
                    detected = types
                    return
                }
                type = types[0]
            case let .failure(error):
                show(error, strings: strings)
                return
            }
        }
        switch await model.change(.add(address: address, type: type)) {
        case .success:
            isAdded = true
        case let .failure(error):
            show(error, strings: strings)
        }
    }

    private func show(_ error: MarketplaceServerError, strings: DashboardMarketplaceStrings) {
        // GitHub was disconnected since: the hint comes back and the next press connects again.
        guard error.code != .gitHubNotConnected else {
            isGitHubConnected = false
            return
        }
        self.error = strings.text(of: error)
    }
}
