import HADashboardUIKit
import SwiftUI

/// The blueprints page of Home Assistant's settings (`ha-blueprint-overview`): the blueprints of
/// automations and of scripts, each with where it comes from. A row starts a new automation or
/// script from its blueprint; its menu has what the frontend's has (show what uses it, share,
/// re-import, delete); the bar's button imports one from an address.
public struct DashboardBlueprintsPage<Host: DashboardAutomationsHost>: View {
    @Environment(\.dashboardAutomationsStrings) private var strings
    @Environment(\.dashboardConfigDestination) private var destination
    @Environment(\.dashboardAutomationEditor) private var openEditor
    @Environment(\.openURL) private var openURL
    @ObservedObject private var host: Host
    private let importURL: String?
    private let opensImport: Bool
    @State private var blueprints: [Blueprint]?
    @State private var hasFailed = false
    @State private var query = ""
    @State private var showsImport = false
    @State private var deleting: Blueprint?
    @State private var reimporting: Blueprint?
    /// A blueprint that is used, so cannot be deleted.
    @State private var inUse: Blueprint?
    @State private var notice: Notice?
    /// The blueprint a new automation or script is being made from.
    @State private var creating: Blueprint?
    @State private var showsEditor = false
    @State private var usedPage: AnyView?
    @State private var showsUsed = false

    private struct Notice: Equatable {
        let title: String
        let message: String
    }

    /// - Parameters:
    ///   - opensImport: whether the page opens on its import sheet, as
    ///     `/config/blueprint/dashboard/import` does.
    ///   - importURL: the address the import sheet starts with.
    public init(host: Host, opensImport: Bool = false, importURL: String? = nil) {
        self.host = host
        self.opensImport = opensImport
        self.importURL = importURL
    }

    public var body: some View {
        let words = strings.blueprints
        Group {
            if let blueprints {
                list(blueprints)
            } else if hasFailed {
                HAEmptyStateView(icon: .alertCircleOutlineIcon, description: words.loadFailed) {}
            } else {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .navigationTitle(words.title)
        .navigationBarTitleDisplayMode(.large)
        .searchable(text: $query, prompt: words.search)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showsImport = true
                } label: {
                    Label(words.importBlueprint, systemSymbol: .squareAndArrowDown)
                }
            }
        }
        .sheet(isPresented: $showsImport) {
            DashboardBlueprintImportSheet(host: host, url: importURL ?? "") {
                Task { await load() }
            }
            .modifier(host.surroundings())
        }
        .alert(words.inUseTitle, isPresented: presence($inUse)) {
            if let blueprint = inUse {
                Button(blueprint.domain == .script ? words.inUseViewScripts : words.inUseViewAutomations) {
                    showUsed(blueprint)
                }
            }
            Button(words.close, role: .cancel) {}
        } message: {
            Text(words.inUseText(inUse?.domain == .script ? words.typeScriptPlural : words.typeAutomationPlural))
        }
        .alert(notice?.title ?? "", isPresented: presence($notice)) {
            Button(words.ok, role: .cancel) {}
        } message: {
            Text(notice?.message ?? "")
        }
        .navigationDestination(isPresented: $showsEditor) {
            if let creating {
                AutomationsRouteView(
                    route: creating.newItemRoute,
                    host: host,
                    initialConfig: creating.newItemConfig
                )
            }
        }
        .navigationDestination(isPresented: $showsUsed) {
            usedPage
        }
        .task {
            await load()
            if opensImport {
                showsImport = true
            }
        }
    }

    private func presence(_ value: Binding<(some Any)?>) -> Binding<Bool> {
        Binding(get: { value.wrappedValue != nil }, set: {
            if !$0 {
                value.wrappedValue = nil
            }
        })
    }

    private func list(_ blueprints: [Blueprint]) -> some View {
        let words = strings.blueprints
        let shown = blueprints.filter { blueprint in
            query.isEmpty || blueprint.name.localizedStandardContains(query)
                || blueprint.path.localizedStandardContains(query)
        }
        return ScrollView {
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
                if shown.isEmpty {
                    HAEmptyStateView(
                        icon: .paletteSwatchOutlineIcon,
                        description: blueprints.isEmpty ? words.noBlueprints : words.noResults
                    ) {}
                }
                ForEach([AutomationsItemDomain.automation, .script], id: \.self) { domain in
                    let ofDomain = shown.filter { $0.domain == domain }
                    if !ofDomain.isEmpty {
                        HAGroupedList(header: domain == .script ? words.typeScript : words.typeAutomation) {
                            ForEach(ofDomain) { blueprint in
                                row(blueprint)
                            }
                        }
                    }
                }
            }
            .padding(DesignSystem.Spaces.two)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .refreshable {
            await load()
        }
    }

    private func source(_ blueprint: Blueprint) -> String {
        let words = strings.blueprints
        if let error = blueprint.error {
            return words.errorInBlueprint(error)
        }
        let source = switch blueprint.sourceType {
        case .local: words.sourceLocal
        case .homeassistant: words.sourceHomeAssistant
        case .community, .unknown: blueprint.author.map(words.sourceAuthor) ?? words.sourceCommunity
        }
        return "\(source) · \(blueprint.path)"
    }

    private func row(_ blueprint: Blueprint) -> some View {
        let words = strings.blueprints
        return HAListItemButton(isDisabled: blueprint.error != nil) {
            create(from: blueprint)
        } content: {
            HAListItemText(
                headline: blueprint.error == nil ? blueprint.name : words.couldNotBeLoaded(blueprint.path),
                supportingText: source(blueprint),
                wrapsSupportingText: true
            )
        } start: {
            EmptyView()
        } end: {
            Menu {
                menu(blueprint)
            } label: {
                Image(systemSymbol: .ellipsis)
                    .frame(width: 44, height: 44)
            }
            .confirmationDialog(
                words.confirmDeleteTitle,
                isPresented: .asking($deleting, about: blueprint),
                titleVisibility: .visible
            ) {
                Button(words.delete, role: .destructive) {
                    Task { await delete(blueprint) }
                }
                Button(words.cancel, role: .cancel) {}
            } message: {
                Text(words.confirmDeleteText(blueprint.name))
            }
            .confirmationDialog(
                words.reImportConfirmTitle,
                isPresented: .asking($reimporting, about: blueprint),
                titleVisibility: .visible
            ) {
                Button(words.reImportConfirmAction) {
                    Task { await reimport(blueprint) }
                }
                Button(words.cancel, role: .cancel) {}
            } message: {
                Text(words.overrideDescription)
            }
        }
    }

    @ViewBuilder
    private func menu(_ blueprint: Blueprint) -> some View {
        let words = strings.blueprints
        let isScript = blueprint.domain == .script
        if blueprint.error == nil {
            Button {
                create(from: blueprint)
            } label: {
                Label(isScript ? words.createScript : words.createAutomation, systemSymbol: .plus)
            }
            Button {
                showUsed(blueprint)
            } label: {
                Label(isScript ? words.viewScripts : words.viewAutomations, systemSymbol: .listBullet)
            }
            Button {
                share(blueprint)
            } label: {
                Label(
                    blueprint.sourceURL == nil ? words.shareBlueprintNoURL : words.shareBlueprint,
                    systemSymbol: .squareAndArrowUp
                )
            }
            .disabled(blueprint.sourceURL == nil)
            Button {
                reimporting = blueprint
            } label: {
                Label(
                    blueprint.sourceURL == nil ? words.reImportBlueprintNoURL : words.reImportBlueprint,
                    systemSymbol: .arrowTriangle2Circlepath
                )
            }
            .disabled(blueprint.sourceURL == nil)
        }
        Button(role: .destructive) {
            Task { await askToDelete(blueprint) }
        } label: {
            Label(words.deleteBlueprint, systemSymbol: .trash)
        }
    }

    // MARK: Actions

    private func load() async {
        var loaded: [Blueprint] = []
        var failed = false
        for domain in [AutomationsItemDomain.automation, .script] {
            switch await host.automations(.blueprints(domain: domain)) {
            case let .success(value): loaded += Blueprint.list(from: value, domain: domain)
            case .failure: failed = true
            }
        }
        hasFailed = failed && loaded.isEmpty
        if !hasFailed {
            blueprints = loaded
        }
    }

    private func create(from blueprint: Blueprint) {
        if let openEditor {
            openEditor(blueprint.newItemRoute, initialConfig: blueprint.newItemConfig)
        } else {
            creating = blueprint
            showsEditor = true
        }
    }

    /// The list of what uses the blueprint, at its address (`/config/<domain>/dashboard?blueprint=`).
    private func showUsed(_ blueprint: Blueprint) {
        var components = URLComponents()
        components.path = "/config/\(blueprint.domain.rawValue)/dashboard"
        components.queryItems = [URLQueryItem(name: "blueprint", value: blueprint.path)]
        let words = strings.blueprints
        if let page = destination(components.string ?? components.path) {
            usedPage = page
            showsUsed = true
        } else {
            host.presentUnavailable(blueprint.domain == .script ? words.viewScripts : words.viewAutomations)
        }
    }

    /// A My Home Assistant link that imports the blueprint, as the frontend shares one.
    private func share(_ blueprint: Blueprint) {
        var components = URLComponents(string: "https://my.home-assistant.io/create-link/")
        components?.queryItems = [
            URLQueryItem(name: "redirect", value: "blueprint_import"),
            URLQueryItem(name: "blueprint_url", value: blueprint.sourceURL),
        ]
        if let url = components?.url {
            openURL(url)
        }
    }

    /// A blueprint something uses cannot be deleted: the frontend looks first, and says so.
    private func askToDelete(_ blueprint: Blueprint) async {
        let type: RelatedItemType = blueprint.domain == .script ? .scriptBlueprint : .automationBlueprint
        switch await host.config(.related(type, id: blueprint.path)) {
        case let .success(related):
            let users = related[blueprint.domain.rawValue]?.arrayValue ?? []
            if users.isEmpty {
                deleting = blueprint
            } else {
                inUse = blueprint
            }
        case .failure:
            notice = Notice(
                title: strings.blueprints.deleteCheckFailedTitle,
                message: strings.blueprints.deleteCheckFailed
            )
        }
    }

    private func delete(_ blueprint: Blueprint) async {
        switch await host.automations(.deleteBlueprint(domain: blueprint.domain, path: blueprint.path)) {
        case .success:
            await load()
        case let .failure(failure):
            notice = Notice(
                title: strings.blueprints.deleteFailedTitle,
                message: failure.message ?? strings.blueprints.failed
            )
        }
    }

    /// Reads the blueprint again from where it came, and writes it over the one kept.
    private func reimport(_ blueprint: Blueprint) async {
        let words = strings.blueprints
        guard let url = blueprint.sourceURL,
              case let .success(answer) = await host.automations(.importBlueprint(url: url)),
              let result = BlueprintImportResult(answer) else {
            notice = Notice(title: words.reImportBlueprint, message: words.reImportSourceNotFound)
            return
        }
        let save = AutomationsServerRequest.saveBlueprint(
            domain: blueprint.domain,
            path: blueprint.path,
            yaml: result.rawData,
            sourceURL: url,
            allowOverride: true
        )
        switch await host.automations(save) {
        case .success:
            notice = Notice(title: words.reImportBlueprint, message: words.reImportSuccess(blueprint.name))
            await load()
        case let .failure(failure):
            notice = Notice(title: words.reImportBlueprint, message: words.reImportSaveError(failure.message ?? ""))
        }
    }
}

#Preview {
    NavigationStack {
        DashboardBlueprintsPage(host: DashboardPanelsPreviewHost(context: DashboardConfigPreviewFixtures.context))
    }
    .environmentObject(DashboardConfigPreviewFixtures.context)
}
