#if !os(macOS)
import CarPlay
import Combine
import Foundation
import HAKit
import Shared

/// Draws a page of a dashboard with CarPlay's own list: the items of each section as condensed
/// elements, under the section's heading, with the dashboard's other views as buttons on top.
///
/// It is a tab, or a page another one opened: an area of the home, a view a card leads to.
@MainActor
final class CarPlayDashboardTemplate: @preconcurrency CarPlayTemplateProvider {
    /// How long an item says at least that its action is being carried out, for it to be read.
    private static let executingDuration: Duration = .seconds(1)
    /// CarPlay stops responding when lists are redrawn in bursts, which is how states arrive.
    private static let refreshInterval: DispatchQueue.SchedulerTimeType.Stride = .milliseconds(500)

    var template: CPListTemplate
    weak var interfaceController: CPInterfaceController?
    /// Set only by tests, which cannot construct a `CPInterfaceController`.
    var navigatorOverride: CarPlayNavigationPresenting?
    private var navigator: CarPlayNavigationPresenting? {
        navigatorOverride ?? interfaceController
    }

    var alertPresenter: CarPlayAlertPresenting? {
        navigator
    }

    /// The server the dashboard is on.
    var serverId: String {
        session.server.identifier.rawValue
    }

    private let session: CarPlayDashboardSession
    private var page: CarPlayDashboardPage
    private var sections: [CarPlayDashboardSection] = []
    private var rows: [CarPlayDashboardRow] = []
    private var viewButtonsSignature: [String] = []
    /// How many of the dashboard's views have a button on top. The others are listed under the page.
    private let maximumViewButtons: Int
    /// The cameras whose still changed while the page wasn't on screen.
    private var outdatedStills: Set<String> = []
    /// The items whose action is being carried out, which say so instead of their state.
    private var executingItemIds: Set<String> = []
    private var child: (any CarPlayTemplateProvider)?
    private var observation: AnyCancellable?
    private var stillObservation: AnyCancellable?
    private var stateObservation: AnyCancellable?
    /// Whether another tab or a page over this one hides it. Nothing is sent to CarPlay meanwhile:
    /// each row takes its images along, and the page being opened waits behind them.
    private var isHidden: Bool
    /// Whether the page waits for CarPlay to open it before it is filled, so that it opens at once.
    private var isWaitingToOpen: Bool

    /// A page as one of the car's tabs.
    ///
    /// - Parameter isOpened: whether the tab is on screen from the start.
    convenience init(tab: CarPlayDashboardTab, session: CarPlayDashboardSession, isOpened: Bool = true) {
        self.init(
            page: CarPlayDashboardPage(tab: tab),
            title: tab.name,
            session: session,
            isPushed: false,
            isHidden: !isOpened
        )
        template.tabTitle = tab.name
        template.tabImage = tab.icon.carPlayIcon()
    }

    init(
        page: CarPlayDashboardPage,
        title: String?,
        session: CarPlayDashboardSession,
        isPushed: Bool,
        isHidden: Bool = false,
        maximumViewButtons: Int? = nil
    ) {
        self.isHidden = isHidden
        self.page = page
        self.maximumViewButtons = maximumViewButtons ?? Self.availableViewButtons
        self.isWaitingToOpen = isPushed
        self.session = session
        self.template = CPListTemplate(title: title, sections: [])
        session.prepare(page)
        self.observation = session.changes
            .throttle(for: Self.refreshInterval, scheduler: DispatchQueue.main, latest: true)
            .sink { [weak self] in
                self?.refresh()
            }
        self.stillObservation = session.cameras.stillChanges.sink { [weak self] in
            self?.stillsDidChange($0)
        }
        // The controls opened from here may be of another server than the scene follows.
        self.stateObservation = session.changes.sink { [weak self] in
            guard let self else { return }
            child?.entitiesStateChange(serverId: serverId, entities: session.context.states.snapshot)
        }
        refresh()
    }

    // MARK: - CarPlayTemplateProvider

    func templateWillDisappear(template: CPTemplate) {
        if template === self.template {
            isHidden = true
        }
        child?.templateWillDisappear(template: template)
    }

    func templateWillAppear(template: CPTemplate) {
        if template === self.template {
            // Coming back to this page means the one it opened is gone.
            child = nil
            isHidden = false
            // The list can't be on screen while CarPlay's video player covers it.
            session.cameras.stopPlayback()
            refresh()
            session.cameras.refreshStills(of: cameras)
        }
        child?.templateWillAppear(template: template)
    }

    func entitiesStateChange(serverId: String, entities: HACachedStates) {
        /* no-op: the dashboards follow every entity of their server themselves */
    }

    func update() {
        refresh()
    }

    // MARK: - Drawing

    /// Fills the page once CarPlay has opened it.
    private func didOpen() {
        guard isWaitingToOpen else { return }
        isWaitingToOpen = false
        refresh()
    }

    /// A page another one covers is on screen too: not every display says when it comes back, and asking
    /// CarPlay blocks the main thread for as long as it takes to receive the images sent to it. Only what
    /// changed is sent, so keeping such a page up to date costs little.
    private var isOnScreen: Bool {
        !isHidden && !isWaitingToOpen
    }

    private func refresh() {
        updateEmptyText()
        guard isOnScreen else { return }
        updateViewButtons()
        update(sections: displayed(session.sections(of: page) + otherViews))
        redrawOutdatedStills()
    }

    private func update(sections newSections: [CarPlayDashboardSection]) {
        guard newSections != sections else { return }
        let hasSameLayout = newSections.map(\.title) == sections.map(\.title)
            && newSections.map { $0.items.map(\.layoutId) } == sections.map { $0.items.map(\.layoutId) }
        sections = newSections
        // Redrawing the whole list drops a tap in progress and jumps, so it is only done when
        // something came or went.
        if hasSameLayout {
            redrawChangedRows()
        } else {
            rebuild()
        }
    }

    private func displayed(_ sections: [CarPlayDashboardSection]) -> [CarPlayDashboardSection] {
        guard !executingItemIds.isEmpty else { return sections }
        return sections.map { section in
            CarPlayDashboardSection(title: section.title, items: section.items.map { item in
                executingItemIds.contains(item.id)
                    ? item.replacingSubtitle(CarPlayEntityListItem.executingSubtitle)
                    : item
            })
        }
    }

    private func updateEmptyText() {
        let text = switch isWaitingToOpen ? .loading : session.status(of: page) {
        case .loading: L10n.CarPlay.State.Loading.title
        case .ready: L10n.CarPlay.Dashboard.Empty.title
        case .notSupported: L10n.CarPlay.Dashboard.NotSupported.title
        }
        guard template.emptyViewSubtitleVariants != [text] else { return }
        template.emptyViewSubtitleVariants = [text]
    }

    private var cameras: [CarPlayCamera] {
        sections.flatMap(\.items).compactMap(\.camera)
    }

    private func rebuild() {
        session.cameras.restoreStills(of: cameras)
        let rowsBySection = sections.map { section in
            CarPlayDashboardRows.rows(
                of: section.items,
                maximumRowSize: CarPlayDashboardRow.Style.available.maximumSize
            ).map { items in
                CarPlayDashboardRow(items: items, cameras: session.cameras) { [weak self] item, completion in
                    guard let self else { return completion() }
                    select(item, completion: completion)
                }
            }
        }
        rows = rowsBySection.flatMap { $0 }
        template.updateSections(zip(sections, rowsBySection).map { section, rows in
            CPListSection(items: rows.map(\.listItem), header: section.title, sectionIndexTitle: nil)
        })
        session.cameras.refreshStills(of: cameras)
    }

    private func redrawChangedRows() {
        let items = Dictionary(
            sections.flatMap(\.items).map { ($0.id, $0) },
            uniquingKeysWith: { first, _ in first }
        )
        rows.forEach { row in row.update(row.items.map { items[$0.id] ?? $0 }) }
    }

    private func stillsDidChange(_ entityIds: Set<String>) {
        outdatedStills.formUnion(entityIds)
        guard isOnScreen else { return }
        redrawOutdatedStills()
    }

    private func redrawOutdatedStills() {
        guard !outdatedStills.isEmpty else { return }
        let entityIds = outdatedStills
        outdatedStills = []
        for row in rows {
            row.update(row.items) { item in item.camera.map { entityIds.contains($0.entityId) } ?? false }
        }
    }

    // MARK: - The dashboard's views

    /// CarPlay had no buttons on top of a list before iOS 26.
    private static var availableViewButtons: Int {
        guard #available(iOS 26.0, macOS 26.0, *) else { return 0 }
        return Int(CPListTemplate.maximumHeaderGridButtonCount)
    }

    private static func icon(of view: HADashboardView) -> MaterialDesignIcons {
        view.icon.map { MaterialDesignIcons(serversideValueNamed: $0, fallback: .viewDashboardIcon) }
            ?? .viewDashboardIcon
    }

    /// The views there is no button for, as a last section of the page.
    private var otherViews: [CarPlayDashboardSection] {
        let selectedId = session.viewId(of: page)
        let views = session.views(of: page).dropFirst(maximumViewButtons).filter { $0.id != selectedId }
        guard !views.isEmpty else { return [] }
        return [CarPlayDashboardSection(title: nil, items: views.map { view in
            CarPlayDashboardItem(
                id: "view:\(view.id)",
                entityId: nil,
                icon: Self.icon(of: view),
                color: .haPrimary.resolvedColor(with: .current),
                title: view.title ?? view.path ?? view.id,
                subtitle: nil,
                selection: .view(view.id)
            )
        })]
    }

    private func updateViewButtons() {
        guard #available(iOS 26.0, macOS 26.0, *) else { return }
        let views = Array(session.views(of: page).prefix(maximumViewButtons))
        let selectedId = session.viewId(of: page)
        let signature = views.map { "\($0.id)|\($0.title ?? "")|\($0.icon ?? "")|\($0.id == selectedId)" }
        guard signature != viewButtonsSignature else { return }
        viewButtonsSignature = signature
        template.headerGridButtons = views.isEmpty ? nil : views.map { view in
            CPGridButton(
                titleVariants: [view.title ?? view.path ?? view.id],
                image: Self.icon(of: view).carPlayGridIcon(color: view.id == selectedId ? .haPrimary : .secondaryLabel),
                handler: showHandler(for: view)
            )
        }
    }

    /// Not private so tests can run it: a `CPGridButton` doesn't give its handler back.
    func showHandler(for view: HADashboardView) -> (CPGridButton) -> Void {
        { [weak self] _ in self?.show(viewId: view.id) }
    }

    /// Shows another view of the dashboard in place, as the tabs of a dashboard do on a phone.
    private func show(viewId: String) {
        guard case let .dashboard(urlPath, _) = page else { return }
        page = .dashboard(urlPath: urlPath, viewPath: viewId)
        refresh()
    }

    // MARK: - Selecting an item

    private func select(_ item: CarPlayDashboardItem, completion: @escaping () -> Void) {
        guard !executingItemIds.contains(item.id) else { return completion() }
        guard let question = item.question else { return run(item, completion: completion) }
        CarPlayConfirmation.present(question: question, on: alertPresenter) { [weak self] in
            self?.run(item, completion: {})
        }
        completion()
    }

    private func run(_ item: CarPlayDashboardItem, completion: @escaping () -> Void) {
        switch item.selection {
        case .none:
            break
        case let .camera(camera):
            // The card shows that it is loading until the player opens.
            session.cameras.play(camera, onFailure: { [weak self] in
                self?.presentOperationFailure($0)
            }, completion: completion)
            return
        case let .page(page):
            open(page, title: item.title)
        case let .view(viewId):
            show(viewId: viewId)
        case .controls:
            openControls(of: item)
        case .mainAction:
            performMainAction(of: item)
        case let .perform(call):
            execute(item) { try await $0.perform(call) }
        }
        completion()
    }

    private func open(_ page: CarPlayDashboardPage, title: String) {
        let next = CarPlayDashboardTemplate(
            page: page,
            title: session.title(of: page) ?? title,
            session: session,
            isPushed: true
        )
        push(next) { [weak next] in
            next?.didOpen()
        }
    }

    private func openControls(of item: CarPlayDashboardItem) {
        guard let entity = item.entityId.flatMap(session.context.states.entity),
              let controls = CarPlayControlScreenFactory.template(entity: entity, server: session.server) else { return }
        push(controls)
    }

    private func push(_ provider: any CarPlayTemplateProvider, completion: (() -> Void)? = nil) {
        var provider = provider
        provider.interfaceController = interfaceController
        let isPushing = navigator?.pushTemplateWithinDepthLimit(provider.template, animated: true) { _, _ in
            completion?()
        }
        if isPushing == true {
            child = provider
        }
    }

    private func performMainAction(of item: CarPlayDashboardItem) {
        guard let entityId = item.entityId else { return }
        let run = { [weak self] in
            guard let self else { return }
            execute(item) { try await $0.performMainAction(entityId: entityId) }
        }
        // A lock always asks, like everywhere else in CarPlay, unless its card just did.
        if Domain(entityId: entityId) == .lock, item.question == nil {
            CarPlayLockConfirmation.show(
                entityName: item.title,
                currentState: session.context.states.state(entityId) ?? "",
                interfaceController: alertPresenter,
                completion: run
            )
        } else {
            run()
        }
    }

    /// Carries out an action while its item says so, and tells the driver when it failed.
    private func execute(
        _ item: CarPlayDashboardItem,
        _ operation: @escaping @MainActor (CarPlayDashboardSession) async throws -> Void
    ) {
        executingItemIds.insert(item.id)
        refresh()
        let finish = { [weak self] in
            self?.executingItemIds.remove(item.id)
            self?.refresh()
        }
        let deadline = CarPlayOperationDeadline(server: session.server) { [weak self] error in
            finish()
            if let error {
                self?.presentOperationFailure(error)
            }
        }
        Task { [session] in
            do {
                try await operation(session)
                // Long enough to be read: the server often answers at once.
                try? await Task.sleep(for: Self.executingDuration)
                deadline.succeed()
            } catch {
                deadline.fail(error)
            }
        }
    }
}
#endif
